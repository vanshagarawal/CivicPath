import SwiftUI

// MARK: - Saving helpers
// The list of saved scheme ids is stored in ContentView as savedRaw
// (@AppStorage), so it is remembered after the app is closed.
// Ids are kept in the order they were saved, joined with commas.

extension ContentView {

    var savedIDs: [String] {
        savedRaw.split(separator: ",").map(String.init)
    }

    func saveScheme(_ id: String) {
        guard !savedIDs.contains(id) else { return }
        savedRaw = (savedIDs + [id]).joined(separator: ",")
    }

    func unsaveScheme(_ id: String) {
        savedRaw = savedIDs.filter { $0 != id }.joined(separator: ",")
    }
}

// MARK: - Saved tab

struct SavedView: View {
    @Binding var code: String
    let savedIDs: [String]
    let matchedIDs: Set<String>
    let onSelect: (Scheme) -> Void
    let onRemove: (String) -> Void
    let onBrowse: () -> Void

    @Environment(\.appLanguage) var lang

    // Newest saved first
    var savedSchemes: [Scheme] {
        savedIDs.reversed().compactMap { id in
            allSchemes.first { $0.id == id }
        }
    }

    var body: some View {
        let schemes = savedSchemes

        ScrollView {
            VStack(spacing: 16) {
                LanguageSwitcher(code: $code)
                    .padding(.top, 4)
                    .appear(delay: 0.0)

                IntroCard(
                    symbol: "bookmark.fill",
                    eyebrow: lang.t("SAVED"),
                    title: lang.t("Your saved schemes"),
                    subtitle: lang.t("Schemes you save stay here, even after you close the app."),
                    readAloudID: "saved-intro",
                    readAloudText: lang.t("Your saved schemes") + ". " + lang.t("Schemes you save stay here, even after you close the app.")
                )
                .appear(delay: 0.04)

                if schemes.isEmpty {
                    emptyState
                        .appear(delay: 0.08)
                } else {
                    HStack {
                        Text(String(schemes.count) + " " + lang.t(schemes.count == 1 ? "scheme" : "schemes"))
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(Theme.muted)
                            .contentTransition(.numericText())

                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 4)

                    VStack(spacing: 12) {
                        ForEach(Array(schemes.enumerated()), id: \.element.id) { index, scheme in
                            VStack(spacing: 6) {
                                SchemeListCard(
                                    scheme: scheme,
                                    isMatch: matchedIDs.contains(scheme.id)
                                ) {
                                    onSelect(scheme)
                                }

                                HStack {
                                    Spacer(minLength: 0)

                                    Button {
                                        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                                            onRemove(scheme.id)
                                        }
                                    } label: {
                                        HStack(spacing: 4) {
                                            Image(systemName: "bookmark.slash")
                                                .font(.system(size: 12, weight: .semibold))

                                            Text(lang.t("Remove"))
                                                .font(.system(size: 12, weight: .semibold))
                                        }
                                        .foregroundStyle(Theme.muted)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 4)
                                        .contentShape(Rectangle())
                                    }
                                    .buttonStyle(.plain)
                                }
                                .padding(.trailing, 4)
                            }
                            .transition(.opacity.combined(with: .move(edge: .trailing)))
                            .appear(delay: min(Double(index) * 0.05, 0.3))
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 24)
            .animation(.spring(response: 0.4, dampingFraction: 0.85), value: savedIDs)
        }
        .scrollIndicators(.hidden)
    }

    // MARK: Nothing saved yet

    var emptyState: some View {
        VStack(spacing: 14) {
            IconTile(symbol: "bookmark", size: 72, iconSize: 34, circle: true)

            Text(lang.t("No saved schemes yet"))
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(Theme.deep)

            Text(lang.t("Open a scheme and tap the bookmark to save it here."))
                .font(.system(size: 14, weight: .regular))
                .foregroundStyle(Theme.onSurfaceVariant)
                .lineSpacing(4)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 290)

            ReadAloudButton(
                id: "saved-empty",
                title: lang.t("No saved schemes yet"),
                textToSpeak: lang.t("No saved schemes yet") + ". " + lang.t("Open a scheme and tap the bookmark to save it here."),
                style: .pill
            )

            PrimaryButton(title: lang.t("Browse schemes")) {
                onBrowse()
            }
            .padding(.top, 6)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .themeCard(border: 0.15, shadow: 0.08)
    }
}

// MARK: - Translations (added to the main table in Translations.swift)

let savedRows: [TranslationRow] = [
    ("SAVED", "सहेजे गए", "સાચવેલ"),
    ("Your saved schemes", "आपकी सहेजी गई योजनाएं", "તમારી સાચવેલી યોજનાઓ"),
    ("Schemes you save stay here, even after you close the app.", "आपकी सहेजी गई योजनाएं ऐप बंद करने के बाद भी यहीं रहती हैं।", "તમે સાચવેલી યોજનાઓ એપ બંધ કર્યા પછી પણ અહીં રહે છે."),
    ("No saved schemes yet", "अभी कोई योजना सहेजी नहीं गई", "હજી કોઈ યોજના સાચવી નથી"),
    ("Open a scheme and tap the bookmark to save it here.", "कोई योजना खोलें और उसे यहाँ सहेजने के लिए बुकमार्क पर टैप करें।", "કોઈ યોજના ખોલો અને તેને અહીં સાચવવા માટે બુકમાર્ક પર ટેપ કરો."),
    ("Browse schemes", "योजनाएं देखें", "યોજનાઓ જુઓ"),
    ("Save this scheme", "यह योजना सहेजें", "આ યોજના સાચવો"),
    ("Remove from saved", "सहेजे हुए से हटाएं", "સાચવેલમાંથી દૂર કરો"),
    ("Remove", "हटाएं", "દૂર કરો")
]

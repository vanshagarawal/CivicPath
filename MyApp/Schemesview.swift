import SwiftUI

// MARK: - One scheme in the browse list

struct SchemeListCard: View {
    let scheme: Scheme
    let isMatch: Bool
    let onTap: () -> Void
    @Environment(\.appLanguage) var lang

    private var spokenSummary: String {
        [
            lang.t(scheme.name),
            lang.t(scheme.category),
            lang.t(scheme.about)
        ].joined(separator: ". ")
    }

    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            Button(action: onTap) {
                HStack(alignment: .top, spacing: 12) {
                    IconTile(symbol: schemeSymbol(scheme.id))

                    VStack(alignment: .leading, spacing: 6) {
                        HStack(alignment: .top, spacing: 6) {
                            Text(lang.t(scheme.name))
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(Theme.ink)
                                .multilineTextAlignment(.leading)
                                .lineLimit(2)
                                .frame(maxWidth: .infinity, alignment: .leading)

                            if isMatch {
                                HStack(spacing: 4) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.system(size: 11, weight: .bold))

                                    Text(lang.t("Matches you"))
                                        .font(.system(size: 11, weight: .bold))
                                }
                                .foregroundStyle(Theme.primaryContainer)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 2)
                                .background(Theme.blush, in: Capsule())
                                .fixedSize()
                            }
                        }

                        Text(lang.t(scheme.about))
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(Theme.muted)
                            .multilineTextAlignment(.leading)

                        Text(lang.t(scheme.category))
                            .font(.system(size: 11, weight: .bold))
                            .tracking(1)
                            .textCase(.uppercase)
                            .foregroundStyle(Theme.primaryContainer)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 3)
                            .background(Theme.surfaceLow, in: Capsule())
                            .padding(.top, 2)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(BouncyButtonStyle())

            VStack(spacing: 10) {
                ReadAloudButton(
                    id: "scheme-card-\(scheme.id)",
                    title: lang.t(scheme.name),
                    textToSpeak: spokenSummary,
                    style: .iconOnly
                )

                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Theme.primaryContainer)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .themeCard(border: 0.15, shadow: 0.06)
    }
}
// MARK: - Schemes tab (search + browse)

struct SchemesView: View {
    @Binding var code: String
    let matchedIDs: Set<String>
    let onSelect: (Scheme) -> Void
    let onHelp: () -> Void

    @Environment(\.appLanguage) var lang
    @Environment(\.voiceInput) var voiceInput
    @Environment(\.readAloud) var readAloud
    @State private var query = ""
    @State private var category: String? = nil     // nil = all categories
    @FocusState private var searchFocused: Bool

    // MARK: Searching

    // Lower-case, ignore accents, trim spaces
    func normalize(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // Everything searchable about a scheme, in all three languages,
    // so a Gujarati word finds a scheme even while the app is in English.
    func searchText(for scheme: Scheme) -> String {
        var parts: [String] = []
        for language in AppLanguage.allCases {
            parts.append(language.t(scheme.name))
            parts.append(language.t(scheme.about))
            parts.append(language.t(scheme.category))
            parts.append(contentsOf: scheme.benefits.map { language.t($0) })
            parts.append(contentsOf: scheme.documents.map { language.t($0) })
        }
        parts.append(contentsOf: schemeKeywords[scheme.id] ?? [])
        return normalize(parts.joined(separator: " "))
    }

    var categories: [String] {
        var seen: [String] = []
        for scheme in allSchemes where !seen.contains(scheme.category) {
            seen.append(scheme.category)
        }
        return seen
    }

    var results: [Scheme] {
        let words = normalize(query)
            .split(separator: " ")
            .map(String.init)

        return allSchemes.filter { scheme in
            if let category, scheme.category != category {
                return false
            }
            if words.isEmpty {
                return true
            }
            let haystack = searchText(for: scheme)
            return words.allSatisfy { haystack.contains($0) }
        }
    }

    func clearAll() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            query = ""
            category = nil
        }
    }

    // MARK: Body

    var body: some View {
        let found = results

        ScrollView {
            VStack(spacing: 16) {
                LanguageSwitcher(code: $code)
                    .padding(.top, 4)
                    .appear(delay: 0.0)

                IntroCard(
                    symbol: "magnifyingglass",
                    eyebrow: lang.t("SCHEMES"),
                    title: lang.t("Browse all schemes"),
                    subtitle: lang.t("Search by name or by what you need, like pension, loan or house."),
                    readAloudID: "schemes-intro",
                    readAloudText: lang.t("Browse all schemes") + ". " + lang.t("Search by name or by what you need, like pension, loan or house.")
                )
                .appear(delay: 0.04)

                searchBar
                    .appear(delay: 0.08)

                categoryChips
                    .appear(delay: 0.12)

                if found.isEmpty {
                    emptyState
                        .appear(delay: 0.0)
                } else {
                    HStack {
                        Text(String(found.count) + " " + lang.t(found.count == 1 ? "scheme" : "schemes"))
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(Theme.muted)
                            .contentTransition(.numericText())

                        Spacer(minLength: 8)

                        HStack(spacing: 4) {
                            Image(systemName: "hand.tap")
                                .font(.system(size: 12))

                            Text(lang.t("Tap a scheme to see benefits and documents."))
                                .font(.system(size: 11, weight: .medium))
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                        }
                        .foregroundStyle(Theme.onSurfaceVariant.opacity(0.8))
                    }
                    .padding(.horizontal, 4)

                    VStack(spacing: 12) {
                        ForEach(Array(found.enumerated()), id: \.element.id) { index, scheme in
                            SchemeListCard(
                                scheme: scheme,
                                isMatch: matchedIDs.contains(scheme.id)
                            ) {
                                searchFocused = false
                                onSelect(scheme)
                            }
                            .appear(delay: min(Double(index) * 0.04, 0.3))
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 24)
            .animation(.spring(response: 0.4, dampingFraction: 0.85), value: found.map(\.id))
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
    }

    // MARK: Search bar

    var searchBar: some View {
        let isListening = voiceInput.isListeningFor("scheme-search")

        return VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(Theme.primaryContainer)

                TextField(lang.t("Search schemes, e.g. pension, loan, house"), text: $query)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(Theme.ink)
                    .focused($searchFocused)
                    .submitLabel(.search)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)

                if !query.isEmpty {
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            query = ""
                        }
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 18))
                            .foregroundStyle(Theme.outline)
                    }
                    .buttonStyle(.plain)
                    .transition(.scale.combined(with: .opacity))
                }

                Button {
                    searchFocused = false
                    voiceInput.toggleListening(
                        targetID: "scheme-search",
                        language: lang,
                        readAloud: readAloud
                    ) { text, _ in
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            query = text
                        }
                    }
                } label: {
                    Image(systemName: isListening ? "stop.fill" : "mic.fill")
                        .font(.system(size: 14, weight: .bold))
                        .symbolEffect(.pulse, isActive: isListening)
                        .foregroundStyle(isListening ? Color.white : Theme.primaryContainer)
                        .frame(width: 34, height: 34)
                        .background(isListening ? Theme.primaryContainer : Theme.blush, in: Circle())
                }
                .buttonStyle(BouncyButtonStyle())
                .sensoryFeedback(.impact, trigger: isListening)
                .accessibilityLabel(Text(lang.t(isListening ? "Stop listening" : "Voice search")))
            }
            .padding(.leading, 16)
            .padding(.trailing, 8)
            .padding(.vertical, 9)
            .background(Color.white, in: Capsule())
            .overlay(
                Capsule().stroke(
                    Theme.primaryContainer.opacity((searchFocused || isListening) ? 0.65 : 0.2),
                    lineWidth: (searchFocused || isListening) ? 1.5 : 1
                )
            )
            .shadow(color: Theme.primaryContainer.opacity(0.06), radius: 6, x: 0, y: 3)
            .animation(.easeInOut(duration: 0.2), value: searchFocused)

            if isListening {
                HStack(spacing: 6) {
                    Image(systemName: "waveform")
                        .font(.system(size: 12, weight: .bold))
                        .symbolEffect(.variableColor.iterative, isActive: true)
                    Text(lang.t("Listening... Speak what you need"))
                        .font(.system(size: 12, weight: .semibold))
                }
                .foregroundStyle(Theme.primaryContainer)
                .padding(.horizontal, 12)
                .transition(.opacity)
            } else if let error = voiceInput.errorMessage {
                Text(error)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Theme.goldText)
                    .padding(.horizontal, 12)
            }
        }
    }

    // MARK: Category chips

    var categoryChips: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) {
                chip(title: lang.t("All"), isSelected: category == nil) {
                    category = nil
                }

                ForEach(categories, id: \.self) { name in
                    chip(title: lang.t(name), isSelected: category == name) {
                        category = (category == name) ? nil : name
                    }
                }
            }
            .padding(.vertical, 2)
        }
        .scrollIndicators(.hidden)
        .scrollClipDisabled()
    }

    func chip(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                action()
            }
        } label: {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(isSelected ? Color.white : Theme.ink)
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(
                    isSelected ? Theme.primaryContainer : Color.white,
                    in: Capsule()
                )
                .overlay(
                    Capsule().stroke(
                        isSelected ? Color.clear : Theme.primaryContainer.opacity(0.2),
                        lineWidth: 1
                    )
                )
        }
        .buttonStyle(BouncyButtonStyle())
        .sensoryFeedback(.selection, trigger: isSelected)
    }

    // MARK: Nothing found

    var emptyState: some View {
        VStack(spacing: 14) {
            IconTile(symbol: "magnifyingglass", size: 72, iconSize: 34, circle: true)

            Text(lang.t("No schemes found"))
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(Theme.deep)

            Text(lang.t("Try a different word, like pension, loan or house, or pick another category."))
                .font(.system(size: 14, weight: .regular))
                .foregroundStyle(Theme.onSurfaceVariant)
                .lineSpacing(4)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 290)

            VStack(spacing: 12) {
                SecondaryButton(title: lang.t("Clear search")) {
                    clearAll()
                }

                SecondaryButton(title: lang.t("Help Desk & FAQ"), symbol: "headphones") {
                    onHelp()
                }
            }
            .padding(.top, 6)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .themeCard(border: 0.15, shadow: 0.08)
    }
}

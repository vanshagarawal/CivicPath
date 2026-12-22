import SwiftUI

// MARK: - Icon for each scheme (SF Symbols)

func schemeSymbol(_ id: String) -> String {
    switch id {
    case "pmjay":
        return "cross.case"
    case "pmay":
        return "house"
    case "ujjwala":
        return "flame"
    case "jandhan":
        return "building.columns"
    case "suryaghar":
        return "sun.max"
    case "nmms":
        return "graduationcap"
    case "kisan":
        return "leaf"
    case "sukanya":
        return "figure.and.child.holdinghands"
    case "widow":
        return "heart"
    case "disability":
        return "figure.roll"
    case "mudra":
        return "wrench.and.screwdriver"
    case "apy":
        return "hourglass"
    default:
        return "doc.text"
    }
}

// MARK: - "Lang: English हिन्दी ગુજરાતી" chips

struct LanguageChips: View {
    @Binding var code: String
    @Environment(\.appLanguage) var lang

    var body: some View {
        HStack(spacing: 8) {
            HStack(spacing: 4) {
                Image(systemName: "globe")
                    .font(.system(size: 12))

                Text(lang.t("Lang") + ":")
                    .font(.system(size: 11, weight: .bold))
            }
            .foregroundStyle(Theme.onSurfaceVariant)

            ForEach(AppLanguage.allCases) { language in
                let isSelected = code == language.rawValue

                Button {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                        code = language.rawValue
                    }
                } label: {
                    Text(language.label)
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(isSelected ? Color.white : Theme.ink)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 5)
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
                        .shadow(color: isSelected ? Color.black.opacity(0.12) : Color.clear, radius: 2, x: 0, y: 1)
                }
                .buttonStyle(BouncyButtonStyle())
            }

            Spacer(minLength: 0)
        }
        .padding(.vertical, 4)
        .sensoryFeedback(.selection, trigger: code)
    }
}

// MARK: - Number that counts up

struct ThemedCountUp: View {
    let target: Int
    @State private var shown = 0

    var body: some View {
        Text(String(shown))
            .font(.system(size: 30, weight: .bold))
            .foregroundStyle(Theme.primaryContainer)
            .contentTransition(.numericText())
            .task {
                shown = 0
                if target > 0 {
                    for n in 1...target {
                        try? await Task.sleep(for: .milliseconds(150))
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            shown = n
                        }
                    }
                }
            }
    }
}

// MARK: - Summary card at the top of the results

struct ResultsHeaderCard: View {
    let count: Int
    var readAloudText: String? = nil
    @Environment(\.appLanguage) var lang

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 14) {
                IconTile(symbol: "scope", size: 44, iconSize: 22, circle: true)

                VStack(alignment: .leading, spacing: 2) {
                    HStack(alignment: .center, spacing: 8) {
                        Text(lang.t("A PLACE TO START"))
                            .font(.system(size: 11, weight: .bold))
                            .tracking(1)
                            .textCase(.uppercase)
                            .foregroundStyle(Theme.primaryContainer)

                        Spacer(minLength: 4)

                        if let readAloudText {
                            ReadAloudButton(
                                id: "results-summary",
                                title: lang.t("Your potential matches"),
                                textToSpeak: readAloudText,
                                style: .pill
                            )
                        }
                    }

                    Text(lang.t("Your potential matches"))
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(Theme.ink)

                    Text(lang.t("These are suggestions based on your answers. Check each scheme's official rules to confirm eligibility."))
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Theme.muted)
                        .padding(.top, 2)
                }
            }

            Rectangle()
                .fill(Theme.primaryContainer.opacity(0.10))
                .frame(height: 1)
                .padding(.top, 14)

            HStack {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    ThemedCountUp(target: count)

                    Text(lang.t("schemes matched"))
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Theme.ink)
                }

                Spacer(minLength: 8)

                HStack(spacing: 4) {
                    Image(systemName: "checkmark.seal")
                        .font(.system(size: 11, weight: .bold))

                    Text(lang.t("Auto Evaluated"))
                        .font(.system(size: 11, weight: .bold))
                }
                .foregroundStyle(Theme.goldText)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(Theme.goldFill, in: Capsule())
                .overlay(Capsule().stroke(Theme.gold, lineWidth: 1))
            }
            .padding(.top, 12)

            HStack(spacing: 4) {
                Image(systemName: "hand.tap")
                    .font(.system(size: 12))

                Text(lang.t("Tap a scheme to see benefits and documents."))
                    .font(.system(size: 11, weight: .medium))
            }
            .foregroundStyle(Theme.onSurfaceVariant.opacity(0.8))
            .padding(.top, 8)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .themeCard(border: 0.15, shadow: 0.08)
    }
}

// MARK: - One scheme card

struct ResultCard: View {
    let scheme: Scheme
    let reason: String
    let onTap: () -> Void
    @Environment(\.appLanguage) var lang

    private var spokenText: String {
        [
            lang.t(scheme.name),
            lang.t(scheme.about),
            lang.t(reason)
        ].filter { !$0.isEmpty }.joined(separator: ". ")
    }

    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            Button(action: onTap) {
                HStack(alignment: .top, spacing: 12) {
                    IconTile(symbol: schemeSymbol(scheme.id))

                    VStack(alignment: .leading, spacing: 4) {
                        HStack(alignment: .top, spacing: 6) {
                            Text(lang.t(scheme.name))
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(Theme.ink)
                                .multilineTextAlignment(.leading)
                                .lineLimit(2)
                                .frame(maxWidth: .infinity, alignment: .leading)

                            HStack(spacing: 4) {
                                Image(systemName: "checkmark.circle")
                                    .font(.system(size: 11, weight: .bold))

                                Text(lang.t("Worth checking"))
                                    .font(.system(size: 11, weight: .bold))
                            }
                            .foregroundStyle(Theme.primaryContainer)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Theme.blush, in: Capsule())
                            .fixedSize()
                        }

                        Text(lang.t(scheme.about))
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(Theme.muted)
                            .multilineTextAlignment(.leading)

                        Rectangle()
                            .fill(Theme.primaryContainer.opacity(0.08))
                            .frame(height: 1)
                            .padding(.top, 6)

                        Text(lang.t(reason))
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(Theme.primaryContainer)
                            .multilineTextAlignment(.leading)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Theme.surfaceLow, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                            .padding(.top, 2)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(BouncyButtonStyle())
            .sensoryFeedback(.selection, trigger: scheme.id)

            VStack(spacing: 10) {
                ReadAloudButton(
                    id: "result-card-\(scheme.id)",
                    title: lang.t(scheme.name),
                    textToSpeak: spokenText,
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

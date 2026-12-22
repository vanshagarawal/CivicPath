import SwiftUI

// MARK: - "Select Language" bar (label on the left, connected pill on the right)

struct CompactLanguageBar: View {
    @Binding var code: String
    @Environment(\.appLanguage) var lang
    @Namespace private var pillSpace

    var body: some View {
        HStack {
            HStack(spacing: 4) {
                Image(systemName: "globe")
                    .font(.system(size: 14))
                    .foregroundStyle(Theme.primary)

                Text(lang.t("Select Language"))
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Theme.onSurfaceVariant)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }

            Spacer(minLength: 8)

            HStack(spacing: 6) {
                ForEach(AppLanguage.allCases) { language in
                    let isSelected = code == language.rawValue

                    Button {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                            code = language.rawValue
                        }
                    } label: {
                        Text(language.label)
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(isSelected ? Color.white : Theme.onSurfaceVariant)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 3)
                            .background {
                                if isSelected {
                                    Capsule()
                                        .fill(Theme.primary)
                                        .matchedGeometryEffect(id: "pill", in: pillSpace)
                                }
                            }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(4)
            .background(Color.white, in: Capsule())
            .overlay(Capsule().stroke(Theme.primary.opacity(0.1), lineWidth: 1))
            .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 1)
        }
        .padding(.vertical, 4)
        .sensoryFeedback(.selection, trigger: code)
    }
}

// MARK: - Outline (secondary) pill button

struct SecondaryButton: View {
    let title: String
    var symbol: String? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let symbol {
                    Image(systemName: symbol)
                        .font(.system(size: 17, weight: .semibold))
                }

                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .tracking(0.3)
            }
            .foregroundStyle(Theme.primaryContainer)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .overlay(Capsule().stroke(Theme.primaryContainer, lineWidth: 1.5))
            .contentShape(Capsule())
        }
        .buttonStyle(BouncyButtonStyle())
    }
}

// MARK: - Empty state card

struct EmptyHeroCard: View {
    @Environment(\.appLanguage) var lang
    @State private var pulse = false

    var body: some View {
        VStack(spacing: 0) {
            // Icon with faint rings
            ZStack {
                Circle()
                    .stroke(Theme.primary.opacity(0.10), lineWidth: 1)
                    .frame(width: 112, height: 112)
                    .scaleEffect(pulse ? 1.08 : 0.96)
                    .opacity(pulse ? 0.4 : 1)

                Circle()
                    .fill(Theme.blush.opacity(0.4))
                    .frame(width: 96, height: 96)

                Circle()
                    .fill(Theme.blush)
                    .frame(width: 64, height: 64)
                    .overlay(Circle().stroke(Theme.primary.opacity(0.2), lineWidth: 1))

                Image(systemName: "text.magnifyingglass")
                    .font(.system(size: 28, weight: .regular))
                    .foregroundStyle(Theme.primary)
            }
            .frame(height: 116)
            .padding(.top, 4)
            .padding(.bottom, 20)

            Text(lang.t("No matches found"))
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(Theme.onSurface)
                .multilineTextAlignment(.center)
                .padding(.bottom, 8)

            Text(lang.t("No potential matches were found based on the filters provided. You can go back and update your household answers or broaden your search criteria."))
                .font(.system(size: 15, weight: .regular))
                .foregroundStyle(Theme.onSurfaceVariant)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .frame(maxWidth: 290)
                .padding(.bottom, 12)

            ReadAloudButton(
                id: "empty-results",
                title: lang.t("No matches found"),
                textToSpeak: [
                    lang.t("No matches found"),
                    lang.t("No potential matches were found based on the filters provided. You can go back and update your household answers or broaden your search criteria."),
                    lang.t("Tip:") + " " + lang.t("Check if your occupation or state criteria can be expanded, or visit your nearest Gram Panchayat / CSC Kendra.")
                ].joined(separator: ". "),
                style: .pill
            )
            .padding(.bottom, 16)

            // Tip box
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 15, weight: .regular))
                    .foregroundStyle(Theme.primary)
                    .frame(width: 32, height: 32)
                    .background(Theme.blush, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                (
                    Text(lang.t("Tip:"))
                        .fontWeight(.semibold)
                        .foregroundStyle(Theme.primary)
                    +
                    Text(" " + lang.t("Check if your occupation or state criteria can be expanded, or visit your nearest Gram Panchayat / CSC Kendra."))
                        .foregroundStyle(Theme.onSurface)
                )
                .font(.system(size: 13, weight: .medium))
                .lineSpacing(2)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(14)
            .background(Color(hex: 0xFFF9F9), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Theme.primary.opacity(0.15), lineWidth: 1)
            )
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .themeCard(border: 0.15, shadow: 0.08)
        .onAppear {
            withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                pulse = true
            }
        }
    }
}

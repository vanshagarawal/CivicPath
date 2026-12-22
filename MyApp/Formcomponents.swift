import SwiftUI

// MARK: - Background

struct ThemeBackground: View {
    var body: some View {
        ZStack {
            Theme.background

            Circle()
                .fill(Theme.primaryContainer.opacity(0.05))
                .frame(width: 290, height: 290)
                .blur(radius: 50)
                .offset(x: -150, y: -330)

            Circle()
                .fill(Theme.rose.opacity(0.05))
                .frame(width: 320, height: 320)
                .blur(radius: 50)
                .offset(x: 190, y: -20)

            Circle()
                .fill(Theme.primaryContainer.opacity(0.04))
                .frame(width: 256, height: 256)
                .blur(radius: 40)
                .offset(x: -170, y: 300)
        }
        .ignoresSafeArea()
    }
}

// MARK: - Small pieces

/// Icon inside a soft blush tile
struct IconTile: View {
    let symbol: String
    var size: CGFloat = 44
    var iconSize: CGFloat = 22
    var circle: Bool = false

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: iconSize, weight: .regular))
            .foregroundStyle(Theme.primaryContainer)
            .frame(width: size, height: size)
            .background(
                Theme.blush,
                in: circle
                    ? AnyShape(Circle())
                    : AnyShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            )
    }
}

/// Burgundy gradient pill button with an arrow
struct PrimaryButton: View {
    let title: String
    var symbol: String = "arrow.right"
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Text(title)
                    .font(.system(size: 15, weight: .semibold))

                Image(systemName: symbol)
                    .font(.system(size: 16, weight: .semibold))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(
                LinearGradient(
                    colors: [Theme.primaryContainer, Theme.rose],
                    startPoint: .leading,
                    endPoint: .trailing
                ),
                in: Capsule()
            )
            .shadow(color: Theme.primaryContainer.opacity(0.25), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(BouncyButtonStyle())
        .sensoryFeedback(.impact, trigger: title)
    }
}

// MARK: - Top bar

struct AppTopBar: View {
    @Binding var code: String
    @Environment(\.appLanguage) var lang

    // The language the button will switch to next
    var nextLanguage: AppLanguage {
        let all = AppLanguage.allCases
        let index = all.firstIndex(where: { $0.rawValue == code }) ?? 0
        return all[(index + 1) % all.count]
    }

    var body: some View {
        HStack {
            HStack(spacing: 10) {
                Image(systemName: "building.columns")
                    .font(.system(size: 16))
                    .foregroundStyle(Theme.primaryContainer)
                    .frame(width: 32, height: 32)
                    .background(Theme.blush, in: Circle())

                Text(lang.t("CivicPath"))
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(Theme.primary)
            }

            Spacer()

            Button {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                    code = nextLanguage.rawValue
                }
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "globe")
                        .font(.system(size: 12, weight: .semibold))

                    Text(nextLanguage.label)
                        .font(.system(size: 12, weight: .semibold))
                }
                .foregroundStyle(Theme.primaryContainer)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Theme.blush, in: Capsule())
                .overlay(Capsule().stroke(Theme.primaryContainer.opacity(0.2), lineWidth: 1))
            }
            .buttonStyle(BouncyButtonStyle())
            .sensoryFeedback(.selection, trigger: code)
        }
        .padding(.horizontal, 20)
        .frame(height: 56)
        .background(Color.white.ignoresSafeArea(edges: .top))
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Theme.outlineVariant.opacity(0.3))
                .frame(height: 1)
        }
        .shadow(color: Color.black.opacity(0.04), radius: 2, x: 0, y: 1)
    }
}

// MARK: - Language switcher (English | हिन्दी | ગુજરાતી)

struct LanguageSwitcher: View {
    @Binding var code: String
    @Namespace private var pillSpace

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppLanguage.allCases) { language in
                let isSelected = code == language.rawValue

                Button {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                        code = language.rawValue
                    }
                } label: {
                    Text(language.label)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(isSelected ? Color.white : Theme.ink)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                        .background {
                            if isSelected {
                                Capsule()
                                    .fill(Theme.primaryContainer)
                                    .matchedGeometryEffect(id: "pill", in: pillSpace)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(Color.white, in: Capsule())
        .overlay(Capsule().stroke(Theme.primaryContainer.opacity(0.2), lineWidth: 1))
        .shadow(color: Theme.primaryContainer.opacity(0.06), radius: 4, x: 0, y: 2)
        .frame(maxWidth: .infinity)
        .sensoryFeedback(.selection, trigger: code)
    }
}

// MARK: - Intro card

struct IntroCard: View {
    let symbol: String
    let eyebrow: String
    let title: String
    let subtitle: String
    var readAloudID: String? = nil
    var readAloudText: String? = nil

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            IconTile(symbol: symbol, size: 48, iconSize: 26, circle: true)

            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .center, spacing: 8) {
                    Text(eyebrow)
                        .font(.system(size: 11, weight: .heavy))
                        .tracking(1)
                        .textCase(.uppercase)
                        .foregroundStyle(Theme.primaryContainer)

                    Spacer(minLength: 4)

                    if let readAloudID, let readAloudText {
                        ReadAloudButton(
                            id: readAloudID,
                            title: title,
                            textToSpeak: readAloudText,
                            style: .pill
                        )
                    }
                }

                Text(title)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(Theme.deep)

                Text(subtitle)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Theme.muted)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .themeCard(border: 0.25, shadow: 0.08)
    }
}

// MARK: - Age card

struct AgeStepperCard: View {
    @Binding var age: Int
    @Environment(\.appLanguage) var lang

    var body: some View {
        HStack {
            HStack(spacing: 12) {
                IconTile(symbol: "birthday.cake", iconSize: 24)

                VStack(alignment: .leading, spacing: 2) {
                    Text(lang.t("Age"))
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(Theme.ink)

                    Text(lang.t("Completed years"))
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(Theme.muted)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }

            Spacer(minLength: 8)

            HStack(spacing: 10) {
                stepButton("minus") {
                    if age > 1 { age -= 1 }
                }

                Text(String(age))
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(Theme.deep)
                    .contentTransition(.numericText())
                    .frame(width: 42)

                stepButton("plus") {
                    if age < 100 { age += 1 }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Theme.surfaceLow, in: Capsule())
            .overlay(Capsule().stroke(Theme.primaryContainer.opacity(0.1), lineWidth: 1))
        }
        .padding(16)
        .themeCard()
        .sensoryFeedback(.selection, trigger: age)
    }

    func stepButton(_ symbol: String, action: @escaping () -> Void) -> some View {
        Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                action()
            }
        } label: {
            Image(systemName: symbol)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 32, height: 32)
                .background(Theme.primaryContainer, in: Circle())
                .shadow(color: Color.black.opacity(0.15), radius: 2, x: 0, y: 1)
        }
        .buttonStyle(BouncyButtonStyle())
    }
}

// MARK: - Tap-to-cycle card (gender, occupation, income)

struct CycleCard: View {
    let symbol: String
    let title: String
    var note: String? = nil
    let value: String
    let action: () -> Void

    var body: some View {
        Button {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                action()
            }
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 12) {
                    IconTile(symbol: symbol)

                    Text(title)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    HStack(spacing: 6) {
                        Text(value)
                            .font(.system(size: 14, weight: .semibold))
                            .lineLimit(1)
                            .id(value)
                            .transition(.push(from: .bottom))

                        Image(systemName: "arrow.triangle.2.circlepath")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .clipped()
                    .foregroundStyle(Theme.primaryContainer)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 7)
                    .background(Theme.blush, in: Capsule())
                    .overlay(Capsule().stroke(Theme.primaryContainer.opacity(0.2), lineWidth: 1))
                    .layoutPriority(1)
                }

                if let note {
                    Text(note)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Theme.muted)
                        .padding(.leading, 56)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .themeCard()
        }
        .buttonStyle(BouncyButtonStyle())
        .sensoryFeedback(.selection, trigger: value)
    }
}

// MARK: - YES / NO toggle rows

struct ThemedToggle: View {
    @Binding var isOn: Bool

    var body: some View {
        Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                isOn.toggle()
            }
        } label: {
            Capsule()
                .fill(isOn ? Theme.primaryContainer : Theme.toggleOff)
                .frame(width: 56, height: 28)
                .overlay(alignment: isOn ? .trailing : .leading) {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 24, height: 24)
                        .shadow(color: Color.black.opacity(0.2), radius: 2, x: 0, y: 1)
                        .padding(2)
                }
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.selection, trigger: isOn)
    }
}

struct ToggleRow: View {
    let symbol: String
    let title: String
    @Binding var isOn: Bool

    var body: some View {
        HStack(spacing: 12) {
            IconTile(symbol: symbol, size: 40, iconSize: 20)

            Text(title)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)

            ThemedToggle(isOn: $isOn)
        }
        .padding(14)
    }
}

struct RowDivider: View {
    var body: some View {
        Rectangle()
            .fill(Theme.outlineVariant.opacity(0.3))
            .frame(height: 1)
    }
}

// MARK: - Bottom navigation bar

struct BottomNavBar: View {
    @Binding var selected: Int
    var showPill: Bool = false
    @Environment(\.appLanguage) var lang

    let tabs: [(symbol: String, label: String)] = [
        ("magnifyingglass", "Schemes"),
        ("checklist", "Eligibility"),
        ("bookmark", "Saved"),
        ("headphones", "Help Desk")
    ]

    var body: some View {
        HStack {
            ForEach(tabs.indices, id: \.self) { index in
                let isSelected = selected == index

                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                        selected = index
                    }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tabs[index].symbol)
                            .font(.system(size: 20, weight: isSelected ? .semibold : .regular))
                            .scaleEffect(isSelected ? 1.1 : 1)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 3)
                            .background(
                                (isSelected && showPill) ? Theme.blush : Color.clear,
                                in: Capsule()
                            )

                        Text(lang.t(tabs[index].label))
                            .font(.system(size: 11, weight: isSelected ? .bold : .semibold))
                    }
                    .foregroundStyle(isSelected ? Theme.primary : Theme.onSurfaceVariant)
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(BouncyButtonStyle())
            }
        }
        .padding(.top, 10)
        .padding(.bottom, 6)
        .background(Color.white.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Theme.outlineVariant.opacity(0.3))
                .frame(height: 1)
        }
        .shadow(color: Theme.deep.opacity(0.08), radius: 10, x: 0, y: -4)
        .sensoryFeedback(.selection, trigger: selected)
    }
}

// MARK: - Placeholder for tabs that are not built yet

struct ComingSoonView: View {
    let symbol: String
    let title: String
    @Environment(\.appLanguage) var lang

    var body: some View {
        VStack(spacing: 14) {
            IconTile(symbol: symbol, size: 72, iconSize: 34, circle: true)

            Text(lang.t(title))
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(Theme.deep)

            Text(lang.t("Coming soon"))
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Theme.muted)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

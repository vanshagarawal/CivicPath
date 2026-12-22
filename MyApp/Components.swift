import SwiftUI

// MARK: - Animated background

struct AppBackground: View {
    @State private var move = false

    var body: some View {
        ZStack {
            Rectangle().fill(.background)

            LinearGradient(
                colors: [Color.green.opacity(0.18), Color.mint.opacity(0.06)],
                startPoint: .top,
                endPoint: .bottom
            )

            // Two soft blobs that slowly drift around
            Circle()
                .fill(Color.green.opacity(0.22))
                .frame(width: 300, height: 300)
                .blur(radius: 70)
                .offset(x: move ? 120 : -120, y: move ? -260 : -160)

            Circle()
                .fill(Color.mint.opacity(0.28))
                .frame(width: 260, height: 260)
                .blur(radius: 70)
                .offset(x: move ? -130 : 140, y: move ? 300 : 200)
        }
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.easeInOut(duration: 7).repeatForever(autoreverses: true)) {
                move = true
            }
        }
    }
}

// MARK: - Card look (use with .card())

struct CardStyle: ViewModifier {
    var tint: Color = .green

    func body(content: Content) -> some View {
        content
            .padding()
            .frame(maxWidth: .infinity)
            .background(.background, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(tint.opacity(0.25), lineWidth: 1)
            )
            .shadow(color: tint.opacity(0.18), radius: 12, x: 0, y: 6)
    }
}

extension View {
    func card(tint: Color = .green) -> some View {
        modifier(CardStyle(tint: tint))
    }

    /// Fades and slides the view up when it first appears. Use delay to stagger.
    func appear(delay: Double = 0) -> some View {
        modifier(AppearModifier(delay: delay))
    }
}

// MARK: - Slide-up entrance animation

struct AppearModifier: ViewModifier {
    let delay: Double
    @State private var shown = false

    func body(content: Content) -> some View {
        content
            .opacity(shown ? 1 : 0)
            .offset(y: shown ? 0 : 30)
            .scaleEffect(shown ? 1 : 0.96)
            .onAppear {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(delay)) {
                    shown = true
                }
            }
    }
}

// MARK: - Button feel

struct BouncyButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.93 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.55), value: configuration.isPressed)
    }
}

struct BigButton: View {
    let title: String
    let action: () -> Void
    @State private var pulse = false

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.title3.bold())
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    LinearGradient(
                        colors: [Color.green, Color.mint],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    in: Capsule()
                )
                .shadow(color: Color.green.opacity(0.4), radius: pulse ? 16 : 6, x: 0, y: 6)
        }
        .buttonStyle(BouncyButtonStyle())
        .sensoryFeedback(.impact, trigger: pulse)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true)) {
                pulse = true
            }
        }
    }
}

// MARK: - Header with floating emoji

struct HeaderCard: View {
    let emoji: String
    let eyebrow: String
    let title: String
    let subtitle: String
    @State private var float = false

    var body: some View {
        VStack(spacing: 8) {
            Text(emoji)
                .font(.system(size: 56))
                .offset(y: float ? -6 : 6)
                .rotationEffect(.degrees(float ? 4 : -4))

            Text(eyebrow)
                .font(.caption.bold())
                .tracking(2)
                .foregroundStyle(Color.green)

            Text(title)
                .font(.largeTitle.bold())
                .multilineTextAlignment(.center)

            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 24)
        .padding(.horizontal)
        .frame(maxWidth: .infinity)
        .background(
            LinearGradient(
                colors: [Color.green.opacity(0.25), Color.mint.opacity(0.12)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 28, style: .continuous)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(Color.green.opacity(0.35), lineWidth: 1.5)
        )
        .onAppear {
            withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                float = true
            }
        }
    }
}

// MARK: - Form pieces

/// A card with a title and a tap-to-cycle value (gender, occupation, income)
struct ChoiceCard: View {
    let title: String
    var note: String? = nil
    let value: String
    let action: () -> Void

    var body: some View {
        VStack(spacing: 10) {
            Text(title)
                .font(.headline)

            if let note {
                Text(note)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Button {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                    action()
                }
            } label: {
                HStack(spacing: 8) {
                    Text(value)
                        .font(.title3.bold())
                        .id(value)
                        .transition(.push(from: .bottom))
                    Image(systemName: "arrow.triangle.2.circlepath")
                        .font(.footnote.bold())
                }
                .clipped()
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(Color.green.opacity(0.15), in: Capsule())
                .foregroundStyle(Color.green)
            }
            .buttonStyle(BouncyButtonStyle())
        }
        .card()
        .sensoryFeedback(.selection, trigger: value)
    }
}

/// A card with a sliding YES / NO switch
struct YesNoCard: View {
    let emoji: String
    let title: String
    @Binding var isOn: Bool
    @Environment(\.appLanguage) var lang

    var body: some View {
        HStack(spacing: 12) {
            Text(emoji)
                .font(.title)

            Text(title)
                .font(.subheadline.bold())
                .frame(maxWidth: .infinity, alignment: .leading)

            Button {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                    isOn.toggle()
                }
            } label: {
                ZStack {
                    Capsule()
                        .fill(isOn ? Color.green : Color.gray.opacity(0.3))

                    Text(lang.t(isOn ? "YES" : "NO"))
                        .font(.caption.bold())
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, alignment: isOn ? .leading : .trailing)
                        .padding(.horizontal, 12)

                    Circle()
                        .fill(.white)
                        .shadow(radius: 2)
                        .frame(width: 32, height: 32)
                        .padding(3)
                        .frame(maxWidth: .infinity, alignment: isOn ? .trailing : .leading)
                }
                .frame(width: 86, height: 38)
            }
            .buttonStyle(BouncyButtonStyle())
        }
        .card()
        .sensoryFeedback(.selection, trigger: isOn)
    }
}

/// Age card with round − and + buttons
struct AgeCard: View {
    @Binding var age: Int
    @Environment(\.appLanguage) var lang

    var body: some View {
        VStack(spacing: 10) {
            Text("🎂  " + lang.t("Age"))
                .font(.headline)

            HStack(spacing: 30) {
                roundButton("minus") {
                    if age > 1 { age -= 1 }
                }

                Text(String(age))
                    .font(.system(size: 44, weight: .bold, design: .rounded))
                    .contentTransition(.numericText())
                    .frame(minWidth: 80)

                roundButton("plus") {
                    if age < 100 { age += 1 }
                }
            }
        }
        .card()
        .sensoryFeedback(.selection, trigger: age)
    }

    func roundButton(_ icon: String, action: @escaping () -> Void) -> some View {
        Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                action()
            }
        } label: {
            Image(systemName: icon)
                .font(.title2.bold())
                .foregroundStyle(.white)
                .frame(width: 48, height: 48)
                .background(Color.green.gradient, in: Circle())
                .shadow(color: Color.green.opacity(0.35), radius: 6, x: 0, y: 3)
        }
        .buttonStyle(BouncyButtonStyle())
    }
}

// MARK: - Results pieces

struct SchemeCard: View {
    let scheme: Scheme
    let reason: String
    let onTap: () -> Void
    @Environment(\.appLanguage) var lang

    var body: some View {
        Button(action: onTap) {
            HStack(alignment: .top, spacing: 14) {
                Text(scheme.emoji)
                    .font(.system(size: 34))
                    .frame(width: 58, height: 58)
                    .background(Color.green.opacity(0.14), in: RoundedRectangle(cornerRadius: 16, style: .continuous))

                VStack(alignment: .leading, spacing: 6) {
                    Text(lang.t(scheme.name))
                        .font(.headline)
                        .multilineTextAlignment(.leading)

                    Text(lang.t(scheme.about))
                        .font(.subheadline)
                        .multilineTextAlignment(.leading)

                    Text(lang.t(reason))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading)

                    Label(lang.t("Worth checking"), systemImage: "checkmark.seal.fill")
                        .font(.caption.bold())
                        .foregroundStyle(Color.green)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Color.green.opacity(0.14), in: Capsule())
                        .padding(.top, 2)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Image(systemName: "chevron.right")
                    .font(.footnote.bold())
                    .foregroundStyle(Color.green)
                    .padding(.top, 4)
            }
            .foregroundStyle(Color.primary)
            .card()
        }
        .buttonStyle(BouncyButtonStyle())
    }
}

/// Number that counts up from 0 when it appears
struct CountUpText: View {
    let target: Int
    @State private var shown = 0

    var body: some View {
        Text(String(shown))
            .font(.system(size: 54, weight: .bold, design: .rounded))
            .foregroundStyle(Color.green)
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


// MARK: - Language picker (sliding pill)

struct LanguagePicker: View {
    @Binding var code: String
    @Namespace private var pillSpace

    var body: some View {
        HStack(spacing: 4) {
            ForEach(AppLanguage.allCases) { language in
                let isSelected = code == language.rawValue

                Button {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                        code = language.rawValue
                    }
                } label: {
                    Text(language.label)
                        .font(.subheadline.bold())
                        .foregroundStyle(isSelected ? Color.white : Color.green)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background {
                            if isSelected {
                                Capsule()
                                    .fill(Color.green.gradient)
                                    .matchedGeometryEffect(id: "pill", in: pillSpace)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(.background, in: Capsule())
        .overlay(Capsule().stroke(Color.green.opacity(0.3), lineWidth: 1))
        .shadow(color: Color.green.opacity(0.15), radius: 8, x: 0, y: 4)
        .sensoryFeedback(.selection, trigger: code)
    }
}

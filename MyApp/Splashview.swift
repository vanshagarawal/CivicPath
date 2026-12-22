import SwiftUI

struct SplashView: View {
    let onFinish: () -> Void
    @Environment(\.appLanguage) var lang

    @State private var logoIn = false
    @State private var outerPulse = false
    @State private var showTitle = false
    @State private var showPill = false
    @State private var showFooter = false
    @State private var dots = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            emblem
                .padding(.bottom, 32)

            titleBlock

            verifiedPill
                .padding(.top, 24)

            Spacer()

            footer
                .padding(.bottom, 24)
        }
        .padding(.horizontal, 20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            ZStack {
                Theme.background
                blobs
            }
            .ignoresSafeArea()
        }
        .task {
            withAnimation(.spring(response: 0.8, dampingFraction: 0.65)) {
                logoIn = true
            }
            outerPulse = true

            try? await Task.sleep(for: .milliseconds(500))
            showTitle = true

            try? await Task.sleep(for: .milliseconds(400))
            showPill = true

            try? await Task.sleep(for: .milliseconds(300))
            showFooter = true
            dots = true

            try? await Task.sleep(for: .milliseconds(1800))
            onFinish()
        }
    }

    // MARK: - Background blurred blobs

    var blobs: some View {
        ZStack {
            Circle()
                .fill(Theme.primary.opacity(0.10))
                .frame(width: 320, height: 320)
                .blur(radius: 80)
                .offset(x: -150, y: -340)

            Circle()
                .fill(Theme.secondaryContainer.opacity(0.20))
                .frame(width: 336, height: 336)
                .blur(radius: 90)
                .offset(x: 190, y: 0)

            Circle()
                .fill(Theme.surfaceHigh.opacity(0.40))
                .frame(width: 288, height: 288)
                .blur(radius: 70)
                .offset(x: -160, y: 390)
        }
    }

    // MARK: - Logo with concentric rings

    var emblem: some View {
        ZStack {
            // Outer ring (softly pulsing)
            Circle()
                .stroke(Theme.primary.opacity(0.08), lineWidth: 1)
                .frame(width: 220, height: 220)
                .opacity(outerPulse ? 0.4 : 1)
                .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: outerPulse)

            // Inner ring
            Circle()
                .stroke(Theme.primary.opacity(0.15), lineWidth: 1)
                .frame(width: 176, height: 176)

            // Badge
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 128, height: 128)
                    .overlay(
                        Circle().stroke(Theme.primary.opacity(0.3), lineWidth: 2)
                    )
                    .shadow(color: Theme.primaryContainer.opacity(0.12), radius: 18, x: 0, y: 12)

                Circle()
                    .fill(Theme.surfaceLow.opacity(0.7))
                    .frame(width: 96, height: 96)
                    .overlay(
                        Circle().stroke(Theme.outlineVariant.opacity(0.4), lineWidth: 1)
                    )

                Image(systemName: "building.columns")
                    .font(.system(size: 40, weight: .regular))
                    .foregroundStyle(Theme.primary)
            }
        }
        .frame(width: 220, height: 220)
        .scaleEffect(logoIn ? 1 : 0.5)
        .opacity(logoIn ? 1 : 0)
    }

    // MARK: - App name and tagline

    var titleBlock: some View {
        VStack(spacing: 8) {
            Text(lang.t("Civic Path"))
                .font(.system(size: 32, weight: .bold))
                .tracking(-0.3)
                .foregroundStyle(Theme.primary)

            Text(lang.t("Find government schemes made for you"))
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(Theme.onSurfaceVariant)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: 320)
        .opacity(showTitle ? 1 : 0)
        .offset(y: showTitle ? 0 : 16)
        .animation(.spring(response: 0.6, dampingFraction: 0.8), value: showTitle)
    }

    // MARK: - Gold credit pill

    var verifiedPill: some View {
        HStack(spacing: 6) {
            Image(systemName: "checkmark.shield")
                .font(.system(size: 12, weight: .semibold))

            Text("App By Vansh Agarwal")
                .font(.system(size: 11, weight: .bold))
                .tracking(0.5)
        }
        .foregroundStyle(Theme.goldText)
        .padding(.horizontal, 12)
        .padding(.vertical, 5)
        .background(Theme.goldFill, in: Capsule())
        .overlay(Capsule().stroke(Theme.gold.opacity(0.4), lineWidth: 1))
        .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 1)
        .opacity(showPill ? 1 : 0)
        .scaleEffect(showPill ? 1 : 0.9)
        .animation(.spring(response: 0.5, dampingFraction: 0.7), value: showPill)
    }

    // MARK: - Loading dots and footer text

    var footer: some View {
        VStack(spacing: 24) {
            HStack(spacing: 8) {
                ForEach(0..<3, id: \.self) { index in
                    Circle()
                        .fill(Theme.primaryContainer)
                        .frame(width: 10, height: 10)
                        .scaleEffect(dots ? 1.15 : 0.85)
                        .opacity(dots ? 1 : 0.35)
                        .animation(
                            .easeInOut(duration: 0.7)
                                .repeatForever(autoreverses: true)
                                .delay(Double(index) * 0.2),
                            value: dots
                        )
                }
            }

            VStack(spacing: 4) {
                HStack(spacing: 6) {
                    Image(systemName: "flag")
                        .font(.system(size: 13, weight: .semibold))

                    Text(lang.t("Empowering Indian Citizens"))
                        .font(.system(size: 12, weight: .bold))
                        .tracking(0.4)
                }
                .foregroundStyle(Theme.primary.opacity(0.9))

                Text(lang.t("Transparent Public Governance"))
                    .font(.system(size: 10, weight: .semibold))
                    .tracking(1)
                    .textCase(.uppercase)
                    .foregroundStyle(Theme.outline)
            }
        }
        .opacity(showFooter ? 1 : 0)
        .offset(y: showFooter ? 0 : 12)
        .animation(.easeOut(duration: 0.6), value: showFooter)
    }
}
#Preview("Full app") {
    ContentView()
}

#Preview("Splash only") {
    SplashView(onFinish: {})
}

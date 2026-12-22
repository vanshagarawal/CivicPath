import SwiftUI

// MARK: - Environment keys for voice managers

@MainActor
private enum VoiceDefaults {
    static let readAloud = ReadAloudManager()
    static let voiceInput = VoiceInputManager()
}

private struct ReadAloudKey: EnvironmentKey {
    static var defaultValue: ReadAloudManager {
        MainActor.assumeIsolated { VoiceDefaults.readAloud }
    }
}

private struct VoiceInputKey: EnvironmentKey {
    static var defaultValue: VoiceInputManager {
        MainActor.assumeIsolated { VoiceDefaults.voiceInput }
    }
}

extension EnvironmentValues {
    var readAloud: ReadAloudManager {
        get { self[ReadAloudKey.self] }
        set { self[ReadAloudKey.self] = newValue }
    }

    var voiceInput: VoiceInputManager {
        get { self[VoiceInputKey.self] }
        set { self[VoiceInputKey.self] = newValue }
    }
}

// MARK: - Read-Aloud Button

struct ReadAloudButton: View {
    enum Style {
        case pill
        case iconOnly
    }

    let id: String
    let title: String
    let textToSpeak: String
    var style: Style = .pill

    @Environment(\.appLanguage) var lang
    @Environment(\.readAloud) var readAloud

    private var isActive: Bool {
        readAloud.isSpeakingItem(id)
    }

    var body: some View {
        Button {
            readAloud.toggleSpeak(text: textToSpeak, title: title, id: id, language: lang)
        } label: {
            switch style {
            case .pill:
                HStack(spacing: 5) {
                    Image(systemName: isActive ? "stop.fill" : "speaker.wave.2.fill")
                        .font(.system(size: 12, weight: .semibold))
                        .symbolEffect(.variableColor.iterative, isActive: isActive)

                    Text(lang.t(isActive ? "Stop" : "Listen"))
                        .font(.system(size: 12, weight: .semibold))
                }
                .foregroundStyle(isActive ? Color.white : Theme.primaryContainer)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isActive ? Theme.primaryContainer : Theme.blush, in: Capsule())
                .overlay(
                    Capsule().stroke(
                        isActive ? Color.clear : Theme.primaryContainer.opacity(0.22),
                        lineWidth: 1
                    )
                )

            case .iconOnly:
                Image(systemName: isActive ? "stop.fill" : "speaker.wave.2.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .symbolEffect(.variableColor.iterative, isActive: isActive)
                    .foregroundStyle(isActive ? Color.white : Theme.primaryContainer)
                    .frame(width: 34, height: 34)
                    .background(isActive ? Theme.primaryContainer : Theme.blush, in: Circle())
                    .overlay(
                        Circle().stroke(
                            isActive ? Color.clear : Theme.primaryContainer.opacity(0.2),
                            lineWidth: 1
                        )
                    )
            }
        }
        .buttonStyle(BouncyButtonStyle())
        .sensoryFeedback(.selection, trigger: isActive)
        .accessibilityLabel(Text(lang.t(isActive ? "Stop reading" : "Read aloud") + ": " + title))
    }
}

// MARK: - Floating Now-Speaking Bar

struct NowSpeakingBar: View {
    let readAloud: ReadAloudManager
    @Environment(\.appLanguage) var lang

    var body: some View {
        if readAloud.isSpeaking {
            HStack(spacing: 10) {
                Image(systemName: "waveform")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Theme.primaryContainer)
                    .symbolEffect(.variableColor.iterative, isActive: true)
                    .frame(width: 32, height: 32)
                    .background(Theme.blush, in: Circle())

                VStack(alignment: .leading, spacing: 1) {
                    Text(lang.t("Reading aloud"))
                        .font(.system(size: 10, weight: .bold))
                        .textCase(.uppercase)
                        .tracking(0.5)
                        .foregroundStyle(Theme.primaryContainer)

                    if let title = readAloud.activeTitle, !title.isEmpty {
                        Text(title)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Theme.ink)
                            .lineLimit(1)
                    }
                }

                Spacer(minLength: 6)

                Button {
                    readAloud.toggleSpeed()
                } label: {
                    Text(lang.t(readAloud.isSlowSpeed ? "Slow" : "Normal"))
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(Theme.primaryContainer)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Theme.blush, in: Capsule())
                        .overlay(Capsule().stroke(Theme.primaryContainer.opacity(0.2), lineWidth: 1))
                }
                .buttonStyle(BouncyButtonStyle())

                Button {
                    readAloud.stop()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "stop.fill")
                            .font(.system(size: 10, weight: .bold))

                        Text(lang.t("Stop"))
                            .font(.system(size: 11, weight: .bold))
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Theme.primaryContainer, in: Capsule())
                }
                .buttonStyle(BouncyButtonStyle())
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Theme.primaryContainer.opacity(0.25), lineWidth: 1)
            )
            .shadow(color: Theme.primaryContainer.opacity(0.14), radius: 10, x: 0, y: 4)
            .padding(.horizontal, 16)
            .padding(.bottom, 8)
            .transition(.move(edge: .bottom).combined(with: .opacity))
        }
    }
}

// MARK: - Voice Form Assistant Card (Speech-to-Text + NLP Form Fill)

struct VoiceFillCard: View {
    let voiceInput: VoiceInputManager
    let readAloud: ReadAloudManager
    let lastChanges: [VoiceFormChange]
    let statusMessage: String?
    let onTapMic: () -> Void
    let onReadSummary: () -> Void

    @Environment(\.appLanguage) var lang

    private let targetID = "eligibility-form"

    private var isListening: Bool {
        voiceInput.isListeningFor(targetID)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 12) {
                ZStack {
                    if isListening {
                        Circle()
                            .fill(Theme.primaryContainer.opacity(0.18))
                            .frame(width: 48 + voiceInput.audioLevel * 18, height: 48 + voiceInput.audioLevel * 18)
                            .animation(.easeOut(duration: 0.12), value: voiceInput.audioLevel)
                    }

                    IconTile(
                        symbol: isListening ? "waveform" : "mic.fill",
                        size: 44,
                        iconSize: 20,
                        circle: true
                    )
                }
                .frame(width: 48, height: 48)

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(lang.t("VOICE ASSISTANT"))
                            .font(.system(size: 10, weight: .heavy))
                            .tracking(1)
                            .foregroundStyle(Theme.primaryContainer)

                        Text(lang.t("AI"))
                            .font(.system(size: 10, weight: .heavy))
                            .foregroundStyle(Theme.goldText)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2)
                            .background(Theme.goldFill, in: Capsule())
                            .overlay(Capsule().stroke(Theme.gold.opacity(0.6), lineWidth: 1))
                    }

                    Text(lang.t("Fill form by voice"))
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(Theme.deep)

                    Text(lang.t("Speak about yourself and we will fill the answers for you."))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Theme.muted)
                        .lineSpacing(2)
                }

                Spacer(minLength: 4)

                ReadAloudButton(
                    id: "voice-example",
                    title: lang.t("Voice example"),
                    textToSpeak: lang.t("Say something like: I am a 45 year old female farmer, income below 3 lakh, I own land and have a bank account."),
                    style: .iconOnly
                )
            }

            // Main mic action button
            Button(action: onTapMic) {
                HStack(spacing: 10) {
                    Image(systemName: isListening ? "stop.circle.fill" : "mic.fill")
                        .font(.system(size: 18, weight: .semibold))
                        .symbolEffect(.pulse, isActive: isListening)

                    Text(lang.t(isListening ? "Listening... Tap when done" : "Tap to speak your details"))
                        .font(.system(size: 14, weight: .semibold))
                }
                .foregroundStyle(isListening ? Color.white : Theme.primaryContainer)
                .frame(maxWidth: .infinity)
                .frame(height: 46)
                .background(
                    isListening
                    ? AnyShapeStyle(LinearGradient(colors: [Theme.primaryContainer, Theme.rose], startPoint: .leading, endPoint: .trailing))
                    : AnyShapeStyle(Theme.blush),
                    in: Capsule()
                )
                .overlay(
                    Capsule().stroke(
                        isListening ? Color.clear : Theme.primaryContainer.opacity(0.25),
                        lineWidth: 1
                    )
                )
            }
            .buttonStyle(BouncyButtonStyle())
            .sensoryFeedback(.impact, trigger: isListening)

            // Live or latest transcript
            if isListening || (!voiceInput.transcript.isEmpty && voiceInput.activeTargetID == nil) {
                let text = voiceInput.transcript
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "quote.opening")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Theme.primaryContainer)
                        .padding(.top, 2)

                    Text(text.isEmpty ? lang.t("Speak now...") : text)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(text.isEmpty ? Theme.muted : Theme.ink)
                        .italic(text.isEmpty)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(12)
                .background(Theme.surfaceLow, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            } else if lastChanges.isEmpty && voiceInput.errorMessage == nil && statusMessage == nil {
                Text(lang.t("Example: \"I am a 45 year old female farmer, income below 3 lakh, I own land.\""))
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Theme.muted)
                    .lineSpacing(2)
            }

            // Error or status notice
            if let error = voiceInput.errorMessage {
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.goldText)
                        .padding(.top, 1)

                    Text(error)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Theme.onSurface)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(10)
                .background(Theme.goldFill, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(Theme.gold.opacity(0.4), lineWidth: 1)
                )
            } else if let statusMessage {
                Text(statusMessage)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Theme.primaryContainer)
            }

            // Extracted field chips
            if !lastChanges.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(lang.t("Updated from your voice:"))
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(Theme.primaryContainer)

                        Spacer()

                        Button(action: onReadSummary) {
                            HStack(spacing: 4) {
                                Image(systemName: "speaker.wave.2.fill")
                                    .font(.system(size: 11))
                                Text(lang.t("Read summary"))
                                    .font(.system(size: 11, weight: .bold))
                            }
                            .foregroundStyle(Theme.primaryContainer)
                        }
                        .buttonStyle(.plain)
                    }

                    FlowChipGrid(items: lastChanges) { change in
                        HStack(spacing: 4) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 10))
                            Text(lang.t(change.labelKey) + ": " + (change.isValueTranslatable ? lang.t(change.valueText) : change.valueText))
                                .font(.system(size: 11, weight: .semibold))
                        }
                        .foregroundStyle(Theme.primary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Theme.blush, in: Capsule())
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .themeCard(border: 0.22, shadow: 0.08)
    }
}

// MARK: - Simple wrapping chip layout (iOS 16+ Layout protocol)

struct FlowChipGrid<Item: Identifiable, Content: View>: View {
    let items: [Item]
    @ViewBuilder let content: (Item) -> Content

    var body: some View {
        ChipFlowLayout(spacing: 6) {
            ForEach(items) { item in
                content(item)
            }
        }
    }
}

struct ChipFlowLayout: Layout {
    var spacing: CGFloat = 6

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? 300
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth && x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        return CGSize(width: maxWidth, height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > bounds.maxX && x > bounds.minX {
                x = bounds.minX
                y += rowHeight + spacing
                rowHeight = 0
            }
            subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}

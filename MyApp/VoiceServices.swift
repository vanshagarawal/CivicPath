import AVFoundation
import Foundation
import Observation
import Speech
import SwiftUI

// MARK: - Read-Aloud Manager (Text-to-Speech)

@Observable
@MainActor
final class ReadAloudManager {
    private(set) var isSpeaking: Bool = false
    private(set) var activeID: String? = nil
    private(set) var activeTitle: String? = nil
    var isSlowSpeed: Bool = false

    private let synthesizer = AVSpeechSynthesizer()
    private let delegateBridge = SpeechSynthesizerDelegateBridge()

    private var lastText: String = ""
    private var lastLanguage: AppLanguage = .english

    init() {
        delegateBridge.onStart = { [weak self] in
            self?.isSpeaking = true
        }
        delegateBridge.onFinishOrCancel = { [weak self] in
            self?.isSpeaking = false
            self?.activeID = nil
            self?.activeTitle = nil
        }
        synthesizer.delegate = delegateBridge
    }

    func isSpeakingItem(_ id: String) -> Bool {
        isSpeaking && activeID == id
    }

    func toggleSpeak(text: String, title: String, id: String, language: AppLanguage) {
        if isSpeakingItem(id) {
            stop()
        } else {
            speak(text: text, title: title, id: id, language: language)
        }
    }

    func speak(text: String, title: String, id: String, language: AppLanguage) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }

        configurePlaybackAudioSession()

        lastText = trimmed
        lastLanguage = language
        activeID = id
        activeTitle = title

        let utterance = AVSpeechUtterance(string: trimmed)
        utterance.voice = bestVoice(for: language)
        utterance.rate = isSlowSpeed ? 0.40 : 0.49
        utterance.pitchMultiplier = 1.0
        utterance.postUtteranceDelay = 0.08

        isSpeaking = true
        synthesizer.speak(utterance)
    }

    func toggleSpeed() {
        isSlowSpeed.toggle()
        if isSpeaking, let id = activeID, let title = activeTitle, !lastText.isEmpty {
            speak(text: lastText, title: title, id: id, language: lastLanguage)
        }
    }

    func stop() {
        if synthesizer.isSpeaking || synthesizer.isPaused {
            synthesizer.stopSpeaking(at: .immediate)
        }
        isSpeaking = false
        activeID = nil
        activeTitle = nil
    }

    private func bestVoice(for language: AppLanguage) -> AVSpeechSynthesisVoice? {
        let available = AVSpeechSynthesisVoice.speechVoices()
        for code in language.fallbackSpeechLocaleIDs {
            if let exact = available.first(where: { $0.language.caseInsensitiveCompare(code) == .orderedSame }) {
                return exact
            }
            let prefix = String(code.prefix(2))
            if let prefixMatch = available.first(where: { $0.language.lowercased().hasPrefix(prefix) }) {
                return prefixMatch
            }
        }
        return AVSpeechSynthesisVoice(language: language.speechLocaleID)
            ?? AVSpeechSynthesisVoice(language: "en-US")
    }

    private func configurePlaybackAudioSession() {
        #if !os(macOS)
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
        try? session.setActive(true, options: [])
        #endif
    }
}

private final class SpeechSynthesizerDelegateBridge: NSObject, AVSpeechSynthesizerDelegate {
    var onStart: (@MainActor () -> Void)?
    var onFinishOrCancel: (@MainActor () -> Void)?

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) {
        Task { @MainActor [weak self] in
            self?.onStart?()
        }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor [weak self] in
            self?.onFinishOrCancel?()
        }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        Task { @MainActor [weak self] in
            self?.onFinishOrCancel?()
        }
    }
}

// MARK: - Voice Input Manager (Speech-to-Text)

@Observable
@MainActor
final class VoiceInputManager {
    private(set) var isListening: Bool = false
    private(set) var transcript: String = ""
    private(set) var audioLevel: CGFloat = 0
    private(set) var errorMessage: String? = nil
    private(set) var activeTargetID: String? = nil

    private var sessionID = UUID()
    private var audioEngine: AVAudioEngine?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private var silenceTimer: Task<Void, Never>?
    private var hasReceivedSpeech: Bool = false
    private var onTranscriptHandler: ((String, Bool) -> Void)?

    func isListeningFor(_ targetID: String) -> Bool {
        isListening && activeTargetID == targetID
    }

    func clearError() {
        errorMessage = nil
    }

    func toggleListening(
        targetID: String,
        language: AppLanguage,
        readAloud: ReadAloudManager? = nil,
        onTranscript: @escaping (_ text: String, _ isFinal: Bool) -> Void
    ) {
        if isListeningFor(targetID) {
            stopListening()
        } else {
            readAloud?.stop()
            Task {
                await startListening(targetID: targetID, language: language, onTranscript: onTranscript)
            }
        }
    }

    func startListening(
        targetID: String,
        language: AppLanguage,
        onTranscript: @escaping (_ text: String, _ isFinal: Bool) -> Void
    ) async {
        stopListening(notifyFinal: false)

        errorMessage = nil
        transcript = ""
        audioLevel = 0
        hasReceivedSpeech = false
        activeTargetID = targetID
        onTranscriptHandler = onTranscript

        let pending = sessionID
        let speechAuthorized = await requestSpeechAuthorization()
        guard sessionID == pending else { return }
        guard speechAuthorized else {
            errorMessage = language.t("Please allow Speech Recognition in Settings to use voice input.")
            activeTargetID = nil
            return
        }

        let micAuthorized = await requestMicrophonePermission()
        guard sessionID == pending else { return }
        guard micAuthorized else {
            errorMessage = language.t("Please allow Microphone access in Settings to use voice input.")
            activeTargetID = nil
            return
        }

        guard let recognizer = makeRecognizer(for: language), recognizer.isAvailable else {
            errorMessage = language.t("Voice recognition is not available right now. Please try again.")
            activeTargetID = nil
            return
        }

        do {
            try beginAudioRecognition(with: recognizer, language: language)
        } catch {
            stopListening(notifyFinal: false)
            errorMessage = language.t("Could not start the microphone. Please try again.")
        }
    }

    func stopListening(notifyFinal: Bool = true) {
        sessionID = UUID()
        silenceTimer?.cancel()
        silenceTimer = nil

        let finalTranscript = transcript.trimmingCharacters(in: .whitespacesAndNewlines)
        let handler = onTranscriptHandler

        audioEngine?.stop()
        audioEngine?.inputNode.removeTap(onBus: 0)
        audioEngine = nil

        recognitionRequest?.endAudio()
        recognitionRequest = nil

        recognitionTask?.cancel()
        recognitionTask = nil

        isListening = false
        audioLevel = 0
        activeTargetID = nil
        onTranscriptHandler = nil
        transcript = ""

        #if !os(macOS)
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        #endif

        if notifyFinal, !finalTranscript.isEmpty {
            handler?(finalTranscript, true)
        }
    }

    private func beginAudioRecognition(with recognizer: SFSpeechRecognizer, language: AppLanguage) throws {
        #if !os(macOS)
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playAndRecord, mode: .measurement, options: [.duckOthers, .defaultToSpeaker])
        try session.setActive(true, options: .notifyOthersOnDeactivation)
        #endif

        let engine = AVAudioEngine()
        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        if recognizer.supportsOnDeviceRecognition {
            request.requiresOnDeviceRecognition = true
        }

        let inputNode = engine.inputNode
        let format = inputNode.outputFormat(forBus: 0)
        guard format.sampleRate > 0, format.channelCount > 0 else {
            throw NSError(domain: "VoiceInput", code: 1, userInfo: nil)
        }

        let activeSession = sessionID
        try inputNode.installAudioTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] readOnly, _ in
            Task { @MainActor [weak self] in
                guard let self, self.sessionID == activeSession, self.isListening else { return }
                let buffer = AVAudioPCMBuffer(copying: readOnly)
                self.recognitionRequest?.append(buffer)
                let level = Self.normalizedRMS(from: buffer)
                self.audioLevel = self.audioLevel * 0.65 + level * 0.35
            }
        }

        engine.prepare()
        try engine.start()

        self.audioEngine = engine
        self.recognitionRequest = request
        self.isListening = true

        recognitionTask = recognizer.recognitionTask(with: request) { [weak self] result, error in
            let text = result?.bestTranscription.formattedString
            let isFinal = result?.isFinal ?? false
            let hasError = error != nil

            Task { @MainActor [weak self] in
                guard let self, self.sessionID == activeSession else { return }
                if let text, !text.isEmpty {
                    self.transcript = text
                    self.hasReceivedSpeech = true
                    if !isFinal {
                        self.onTranscriptHandler?(text, false)
                        self.resetSilenceTimer()
                    }
                }
                if isFinal {
                    self.stopListening(notifyFinal: true)
                } else if hasError, self.isListening {
                    if !self.transcript.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        self.stopListening(notifyFinal: true)
                    } else {
                        self.stopListening(notifyFinal: false)
                        self.errorMessage = language.t("Could not hear clearly. Please tap the mic and try again.")
                    }
                }
            }
        }
    }

    private func resetSilenceTimer() {
        silenceTimer?.cancel()
        silenceTimer = Task { @MainActor [weak self] in
            try? await Task.sleep(for: .seconds(2.4))
            guard !Task.isCancelled, let self, self.isListening, self.hasReceivedSpeech else { return }
            self.stopListening(notifyFinal: true)
        }
    }

    private func makeRecognizer(for language: AppLanguage) -> SFSpeechRecognizer? {
        for localeID in language.fallbackSpeechLocaleIDs {
            if let recognizer = SFSpeechRecognizer(locale: Locale(identifier: localeID)), recognizer.isAvailable {
                return recognizer
            }
        }
        return SFSpeechRecognizer()
    }

    private func requestSpeechAuthorization() async -> Bool {
        let current = SFSpeechRecognizer.authorizationStatus()
        if current == .authorized { return true }
        if current == .denied || current == .restricted { return false }

        return await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status == .authorized)
            }
        }
    }

    private func requestMicrophonePermission() async -> Bool {
        #if os(macOS)
        switch AVCaptureDevice.authorizationStatus(for: .audio) {
        case .authorized:
            return true
        case .notDetermined:
            return await AVCaptureDevice.requestAccess(for: .audio)
        default:
            return false
        }
        #else
        if #available(iOS 17.0, *) {
            switch AVAudioApplication.shared.recordPermission {
            case .granted:
                return true
            case .undetermined:
                return await AVAudioApplication.requestRecordPermission()
            default:
                return false
            }
        } else {
            return await withCheckedContinuation { continuation in
                AVAudioSession.sharedInstance().requestRecordPermission { granted in
                    continuation.resume(returning: granted)
                }
            }
        }
        #endif
    }

    nonisolated private static func normalizedRMS(from buffer: AVAudioPCMBuffer) -> CGFloat {
        guard let channelData = buffer.floatChannelData?[0] else { return 0 }
        let frameLength = Int(buffer.frameLength)
        guard frameLength > 0 else { return 0 }

        var sum: Float = 0
        for i in 0..<frameLength {
            let sample = channelData[i]
            sum += sample * sample
        }
        let rms = sqrt(sum / Float(frameLength))
        let clamped = min(max((rms - 0.01) * 14.0, 0), 1)
        return CGFloat(clamped)
    }
}

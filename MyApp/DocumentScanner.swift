import SwiftUI
import VisionKit
import Vision
import PhotosUI

// Everything here runs ON THE DEVICE. Images and the text read from them are
// never saved, logged or sent anywhere. Only a yes/no result is kept in memory.

// MARK: - What we can check

enum DocKind {
    case aadhaar
    case pan
}

enum NameMatch {
    case match
    case partial
    case none
}

struct ScanResult {
    var numberFound: Bool
    var numberValid: Bool
    var maskedNumber: String        // never the full number
    var nameMatch: NameMatch

    var looksGood: Bool {
        numberFound && numberValid && nameMatch != .none
    }
}

// MARK: - Checking logic

enum DocumentChecker {

    // Which documents from Schemes.swift we know how to check
    static func kind(for docName: String) -> DocKind? {
        switch docName {
        case "Aadhaar card":
            return .aadhaar
        case "PAN card":
            return .pan
        default:
            return nil
        }
    }

    static func analyze(images: [UIImage], kind: DocKind, expectedName: String) async throws -> ScanResult {
        var lines: [String] = []
        for image in images {
            lines.append(contentsOf: try await recognizeText(in: image))
        }
        return evaluate(text: lines.joined(separator: " "), kind: kind, expectedName: expectedName)
    }

    // Apple Vision text recognition (on device)
    static func recognizeText(in image: UIImage) async throws -> [String] {
        guard let cgImage = image.cgImage else {
            return []
        }

        return try await withCheckedThrowingContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                let request = VNRecognizeTextRequest()
                request.recognitionLevel = .accurate
                request.usesLanguageCorrection = false
                let handler = VNImageRequestHandler(cgImage: cgImage, orientation: .up)
                do {
                    try handler.perform([request])
                    let lines = (request.results ?? []).compactMap { $0.topCandidates(1).first?.string }
                    continuation.resume(returning: lines)
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    static func evaluate(text: String, kind: DocKind, expectedName: String) -> ScanResult {
        let upper = text.uppercased()
        var found = false
        var valid = false
        var masked = ""

        switch kind {
        case .aadhaar:
            let numbers = allMatches(in: upper, pattern: "\\b[0-9]{4}\\s?[0-9]{4}\\s?[0-9]{4}\\b")
            if !numbers.isEmpty {
                found = true
                for number in numbers {
                    let digits = number.filter { $0.isNumber }
                    if verhoeffIsValid(digits) {
                        valid = true
                        masked = "XXXX XXXX " + digits.suffix(4)
                        break
                    }
                }
                if !valid, let first = numbers.first {
                    masked = "XXXX XXXX " + first.filter { $0.isNumber }.suffix(4)
                }
            } else if let maskedCard = allMatches(in: upper, pattern: "[X*]{4}\\s?[X*]{4}\\s?[0-9]{4}").first {
                // Masked Aadhaar: only the last 4 digits are printed, so only the format can be seen
                found = true
                valid = true
                masked = "XXXX XXXX " + maskedCard.suffix(4)
            }

        case .pan:
            if let pan = allMatches(in: upper, pattern: "\\b[A-Z]{5}[0-9]{4}[A-Z]\\b").first {
                found = true
                valid = true
                masked = String(pan.prefix(2)) + "XXXXXX" + String(pan.suffix(2))
            }
        }

        return ScanResult(
            numberFound: found,
            numberValid: valid,
            maskedNumber: masked,
            nameMatch: matchName(expectedName, in: text)
        )
    }

    // Compares word by word, ignoring case and punctuation
    static func matchName(_ expected: String, in text: String) -> NameMatch {
        let tokens = words(expected).filter { $0.count >= 2 }
        if tokens.isEmpty {
            return .none
        }

        let documentWords = Set(words(text))
        let hits = tokens.filter { documentWords.contains($0) }.count

        if hits == tokens.count {
            return .match
        }
        if hits > 0 && hits * 2 >= tokens.count {
            return .partial
        }
        return .none
    }

    static func words(_ text: String) -> [String] {
        let cleaned = String(text.uppercased().map { $0.isLetter || $0.isNumber ? $0 : " " })
        return cleaned.split(separator: " ").map(String.init)
    }

    static func allMatches(in text: String, pattern: String) -> [String] {
        guard let regex = try? NSRegularExpression(pattern: pattern) else {
            return []
        }
        let range = NSRange(text.startIndex..., in: text)
        return regex.matches(in: text, range: range).compactMap { match in
            Range(match.range, in: text).map { String(text[$0]) }
        }
    }

    // Aadhaar numbers end in a Verhoeff check digit, so most mistakes
    // and random 12-digit numbers fail this test.
    static func verhoeffIsValid(_ number: String) -> Bool {
        let d = [
            [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
            [1, 2, 3, 4, 0, 6, 7, 8, 9, 5],
            [2, 3, 4, 0, 1, 7, 8, 9, 5, 6],
            [3, 4, 0, 1, 2, 8, 9, 5, 6, 7],
            [4, 0, 1, 2, 3, 9, 5, 6, 7, 8],
            [5, 9, 8, 7, 6, 0, 4, 3, 2, 1],
            [6, 5, 9, 8, 7, 1, 0, 4, 3, 2],
            [7, 6, 5, 9, 8, 2, 1, 0, 4, 3],
            [8, 7, 6, 5, 9, 3, 2, 1, 0, 4],
            [9, 8, 7, 6, 5, 4, 3, 2, 1, 0]
        ]
        let p = [
            [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
            [1, 5, 7, 6, 2, 8, 3, 0, 9, 4],
            [5, 8, 0, 3, 7, 9, 6, 1, 4, 2],
            [8, 9, 1, 6, 0, 4, 3, 5, 2, 7],
            [9, 4, 5, 3, 1, 2, 6, 8, 7, 0],
            [4, 2, 8, 6, 5, 7, 3, 9, 0, 1],
            [2, 7, 9, 3, 8, 0, 6, 4, 1, 5],
            [7, 0, 4, 6, 9, 1, 3, 2, 5, 8]
        ]

        let digits = number.compactMap { $0.wholeNumberValue }
        if digits.count != 12 {
            return false
        }

        var c = 0
        for (i, digit) in digits.reversed().enumerated() {
            c = d[c][p[i % 8][digit]]
        }
        return c == 0
    }
}

// MARK: - Apple's document camera

struct DocumentCameraView: UIViewControllerRepresentable {
    let onFinish: ([UIImage]) -> Void
    let onCancel: () -> Void

    func makeUIViewController(context: Context) -> VNDocumentCameraViewController {
        let controller = VNDocumentCameraViewController()
        controller.delegate = context.coordinator
        return controller
    }

    func updateUIViewController(_ uiViewController: VNDocumentCameraViewController, context: Context) { }

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    final class Coordinator: NSObject, VNDocumentCameraViewControllerDelegate {
        let parent: DocumentCameraView

        init(parent: DocumentCameraView) {
            self.parent = parent
        }

        func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFinishWith scan: VNDocumentCameraScan) {
            var images: [UIImage] = []
            for index in 0..<scan.pageCount {
                images.append(scan.imageOfPage(at: index))
            }
            parent.onFinish(images)
        }

        func documentCameraViewControllerDidCancel(_ controller: VNDocumentCameraViewController) {
            parent.onCancel()
        }

        func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFailWithError error: Error) {
            parent.onCancel()
        }
    }
}

// MARK: - The sheet the user sees

struct DocumentScanSheet: View {
    let docName: String
    let onReady: () -> Void

    @Environment(\.dismiss) var dismiss
    @Environment(\.appLanguage) var lang

    @State private var name = ""
    @State private var showCamera = false
    @State private var isChecking = false
    @State private var result: ScanResult? = nil
    @State private var errorText = ""
    @State private var pickerItem: PhotosPickerItem? = nil

    var kind: DocKind? {
        DocumentChecker.kind(for: docName)
    }

    var canScan: Bool {
        name.trimmingCharacters(in: .whitespaces).count >= 2 && !isChecking
    }

    var body: some View {
        ZStack {
            ThemeBackground()

            ScrollView {
                VStack(spacing: 16) {
                    header

                    // Privacy note
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "lock.shield")
                            .font(.system(size: 16))

                        Text(lang.t("Checked on your phone only. Photos and numbers are not saved or sent anywhere."))
                            .font(.system(size: 13, weight: .medium))
                            .lineSpacing(3)
                            .multilineTextAlignment(.leading)
                    }
                    .foregroundStyle(Theme.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 4)

                    nameCard
                    actionButtons

                    if isChecking {
                        HStack(spacing: 8) {
                            ProgressView()
                            Text(lang.t("Checking on your device..."))
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(Theme.muted)
                        }
                    }

                    if !errorText.isEmpty {
                        Text(lang.t(errorText))
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(Theme.rose)
                            .multilineTextAlignment(.center)
                    }

                    if let result {
                        resultCard(result)
                    }

                    SecondaryButton(title: lang.t("Close")) {
                        dismiss()
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)
        }
        .fullScreenCover(isPresented: $showCamera) {
            DocumentCameraView(
                onFinish: { images in
                    showCamera = false
                    Task { await check(images) }
                },
                onCancel: {
                    showCamera = false
                }
            )
            .ignoresSafeArea()
        }
        .onChange(of: pickerItem) { _, item in
            guard let item else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    await check([image])
                }
                pickerItem = nil
            }
        }
    }

    // MARK: Pieces

    var header: some View {
        HStack(spacing: 12) {
            IconTile(symbol: "doc.viewfinder", size: 44, iconSize: 22, circle: true)

            VStack(alignment: .leading, spacing: 2) {
                Text(lang.t("Check this document"))
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(Theme.deep)

                Text(lang.t(docName))
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Theme.primaryContainer)
            }

            Spacer(minLength: 0)
        }
    }

    var nameCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(lang.t("Your name, as printed on the document (English)"))
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Theme.ink)

            TextField(lang.t("Full name"), text: $name)
                .font(.system(size: 16, weight: .medium))
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
                .padding(12)
                .background(Theme.surfaceLow, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .themeCard(border: 0.15, shadow: 0.08)
    }

    var actionButtons: some View {
        VStack(spacing: 12) {
            PrimaryButton(title: lang.t("Scan with camera"), symbol: "camera") {
                if VNDocumentCameraViewController.isSupported {
                    errorText = ""
                    showCamera = true
                } else {
                    errorText = "Document camera is not available on this device. Use Choose from Photos."
                }
            }
            .opacity(canScan ? 1 : 0.5)
            .disabled(!canScan)

            PhotosPicker(selection: $pickerItem, matching: .images) {
                HStack(spacing: 8) {
                    Image(systemName: "photo")
                        .font(.system(size: 17, weight: .semibold))

                    Text(lang.t("Choose from Photos"))
                        .font(.system(size: 14, weight: .semibold))
                }
                .foregroundStyle(Theme.primaryContainer)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .overlay(Capsule().stroke(Theme.primaryContainer, lineWidth: 1.5))
            }
            .opacity(canScan ? 1 : 0.5)
            .disabled(!canScan)
        }
    }

    func resultCard(_ result: ScanResult) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            checkRow(
                ok: result.numberFound,
                text: result.numberFound
                    ? lang.t("Number found") + ": " + result.maskedNumber
                    : lang.t("Number not found")
            )

            checkRow(
                ok: result.numberFound && result.numberValid,
                text: result.numberValid
                    ? lang.t("Number format looks valid")
                    : lang.t("Number format does not look valid")
            )

            switch result.nameMatch {
            case .match:
                checkRow(ok: true, text: lang.t("Name matches"))
            case .partial:
                checkRow(ok: true, text: lang.t("Name partly matches"))
            case .none:
                checkRow(ok: false, text: lang.t("Name not found"))
            }

            Text(lang.t("This is only a readiness check, not official verification. The department makes the final decision."))
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Theme.muted)
                .lineSpacing(3)
                .multilineTextAlignment(.leading)

            if result.looksGood {
                PrimaryButton(title: lang.t("Mark as ready"), symbol: "checkmark") {
                    onReady()
                    dismiss()
                }
            } else {
                Text(lang.t("Try again in good light, with the whole document in view and the camera held steady."))
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Theme.primaryContainer)
                    .multilineTextAlignment(.leading)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .themeCard(border: 0.15, shadow: 0.08)
    }

    func checkRow(ok: Bool, text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: ok ? "checkmark.circle.fill" : "xmark.circle.fill")
                .font(.system(size: 20))
                .foregroundStyle(ok ? Theme.primaryContainer : Theme.rose)

            Text(text)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(Theme.onSurface)
                .multilineTextAlignment(.leading)
        }
    }

    // MARK: Running the check

    @MainActor
    func check(_ images: [UIImage]) async {
        guard let kind else {
            errorText = "This document cannot be checked yet."
            return
        }

        isChecking = true
        errorText = ""
        result = nil

        do {
            result = try await DocumentChecker.analyze(images: images, kind: kind, expectedName: name)
        } catch {
            errorText = "Could not read the document. Try again in good light."
        }
        isChecking = false
    }
}

let docScanRows: [TranslationRow] = [
    ("Check this document", "इस दस्तावेज़ की जाँच करें", "આ દસ્તાવેજ તપાસો"),
    ("Scan and check", "स्कैन करें और जाँचें", "સ્કેન કરો અને તપાસો"),
    ("Checked on your phone only. Photos and numbers are not saved or sent anywhere.", "जाँच केवल आपके फ़ोन पर होती है। फ़ोटो और नंबर कहीं सेव या भेजे नहीं जाते।", "તપાસ ફક્ત તમારા ફોન પર થાય છે. ફોટા અને નંબર ક્યાંય સાચવવામાં કે મોકલવામાં આવતા નથી."),
    ("Your name, as printed on the document (English)", "दस्तावेज़ पर छपा आपका नाम (अंग्रेज़ी में)", "દસ્તાવેજ પર છપાયેલું તમારું નામ (અંગ્રેજીમાં)"),
    ("Full name", "पूरा नाम", "પૂરું નામ"),
    ("Scan with camera", "कैमरे से स्कैन करें", "કેમેરાથી સ્કેન કરો"),
    ("Choose from Photos", "फ़ोटो से चुनें", "ફોટામાંથી પસંદ કરો"),
    ("Checking on your device...", "आपके डिवाइस पर जाँच हो रही है...", "તમારા ડિવાઇસ પર તપાસ થઈ રહી છે..."),
    ("Number found", "नंबर मिला", "નંબર મળ્યો"),
    ("Number not found", "नंबर नहीं मिला", "નંબર મળ્યો નથી"),
    ("Number format looks valid", "नंबर का प्रारूप सही लगता है", "નંબરનું ફોર્મેટ સાચું લાગે છે"),
    ("Number format does not look valid", "नंबर का प्रारूप सही नहीं लगता", "નંબરનું ફોર્મેટ સાચું લાગતું નથી"),
    ("Name matches", "नाम मेल खाता है", "નામ મેળ ખાય છે"),
    ("Name partly matches", "नाम आंशिक रूप से मेल खाता है", "નામ આંશિક રીતે મેળ ખાય છે"),
    ("Name not found", "नाम नहीं मिला", "નામ મળ્યું નથી"),
    ("This is only a readiness check, not official verification. The department makes the final decision.", "यह केवल तैयारी की जाँच है, आधिकारिक सत्यापन नहीं। अंतिम निर्णय विभाग लेता है।", "આ ફક્ત તૈયારીની ચકાસણી છે, સત્તાવાર ચકાસણી નથી. અંતિમ નિર્ણય વિભાગ લે છે."),
    ("Mark as ready", "तैयार के रूप में चिह्नित करें", "તૈયાર તરીકે ચિહ્નિત કરો"),
    ("Try again in good light, with the whole document in view and the camera held steady.", "अच्छी रोशनी में दोबारा कोशिश करें, पूरा दस्तावेज़ दिखे और कैमरा स्थिर रखें।", "સારા પ્રકાશમાં ફરી પ્રયાસ કરો, આખો દસ્તાવેજ દેખાય અને કેમેરા સ્થિર રાખો."),
    ("Document camera is not available on this device. Use Choose from Photos.", "इस डिवाइस पर डॉक्यूमेंट कैमरा उपलब्ध नहीं है। 'फ़ोटो से चुनें' का उपयोग करें।", "આ ડિવાઇસ પર ડૉક્યુમેન્ટ કેમેરા ઉપલબ્ધ નથી. 'ફોટામાંથી પસંદ કરો' નો ઉપયોગ કરો."),
    ("Could not read the document. Try again in good light.", "दस्तावेज़ पढ़ा नहीं जा सका। अच्छी रोशनी में दोबारा कोशिश करें।", "દસ્તાવેજ વાંચી શકાયો નથી. સારા પ્રકાશમાં ફરી પ્રયાસ કરો."),
    ("This document cannot be checked yet.", "इस दस्तावेज़ की जाँच अभी संभव नहीं है।", "આ દસ્તાવેજની તપાસ હજી શક્ય નથી.")
]

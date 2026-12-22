import Foundation
import NaturalLanguage

// MARK: - Structured form state

struct VoiceFormSnapshot: Equatable {
    var age: Int
    var gender: String
    var occupation: String
    var income: String
    var ownsLand: Bool
    var hasBank: Bool
    var hasDisability: Bool
    var isWidow: Bool
    var hasDaughter: Bool
}

struct VoiceFormChange: Identifiable, Equatable {
    let id: String
    let labelKey: String
    let valueText: String
    let isValueTranslatable: Bool
}

struct VoiceFormParseResult {
    let updated: VoiceFormSnapshot
    let changes: [VoiceFormChange]
    let detectedLanguage: AppLanguage?
    let shouldSubmitSearch: Bool
}

// MARK: - On-device AI / NLP Form & Intent Parser

enum VoiceFormParser {
    static func parse(_ rawText: String, current: VoiceFormSnapshot) -> VoiceFormParseResult {
        let normalized = normalizeDigitsAndCase(rawText)
        let detectedLanguage = detectLanguage(for: rawText)
        var next = current
        var changes: [VoiceFormChange] = []

        // 1. Age
        if let parsedAge = extractAge(from: normalized), parsedAge != current.age {
            next.age = parsedAge
            changes.append(VoiceFormChange(
                id: "age",
                labelKey: "Age",
                valueText: String(parsedAge),
                isValueTranslatable: false
            ))
        }

        // 2. Widow & Daughter (detect before gender so "daughter" never sets gender)
        if let widow = extractBoolean(
            in: normalized,
            positives: ["widow", "vidhwa", "widowed", "विधवा", "વિધવા"]
        ) {
            if widow != current.isWidow {
                next.isWidow = widow
                changes.append(VoiceFormChange(
                    id: "widow",
                    labelKey: "I am a widow",
                    valueText: widow ? "YES" : "NO",
                    isValueTranslatable: true
                ))
            }
            if widow, extractGender(from: normalized) == nil, current.gender != "Female" {
                next.gender = "Female"
                changes.append(VoiceFormChange(
                    id: "gender",
                    labelKey: "Gender",
                    valueText: "Female",
                    isValueTranslatable: true
                ))
            }
        }

        // 3. Gender
        if let parsedGender = extractGender(from: normalized), parsedGender != next.gender {
            next.gender = parsedGender
            changes.append(VoiceFormChange(
                id: "gender",
                labelKey: "Gender",
                valueText: parsedGender,
                isValueTranslatable: true
            ))
        }

        // 4. Occupation
        if let parsedOccupation = extractOccupation(from: normalized), parsedOccupation != current.occupation {
            next.occupation = parsedOccupation
            changes.append(VoiceFormChange(
                id: "occupation",
                labelKey: "Primary occupation",
                valueText: parsedOccupation,
                isValueTranslatable: true
            ))
        }

        // 5. Income
        if let parsedIncome = extractIncome(from: normalized), parsedIncome != current.income {
            next.income = parsedIncome
            changes.append(VoiceFormChange(
                id: "income",
                labelKey: "Annual family income",
                valueText: parsedIncome,
                isValueTranslatable: true
            ))
        }

        // 6. Land ownership
        if let land = extractBoolean(
            in: normalized,
            positives: [
                "agricultural land", "farm land", "farmland", "own land", "have land",
                "kheti", "zameen", "jameen", "land",
                "खेती की जमीन", "खेती की ज़मीन", "जमीन", "ज़मीन", "खेत",
                "ખેતીની જમીન", "જમીન", "ખેતર"
            ]
        ), land != current.ownsLand {
            next.ownsLand = land
            changes.append(VoiceFormChange(
                id: "land",
                labelKey: "I own agricultural land",
                valueText: land ? "YES" : "NO",
                isValueTranslatable: true
            ))
        }

        // 7. Bank account
        if let bank = extractBoolean(
            in: normalized,
            positives: [
                "bank account", "bank khata", "jan dhan", "savings account",
                "बैंक खाता", "बैंक अकाउंट", "खाता",
                "બેંક ખાતું", "બેંક એકાઉન્ટ", "ખાતું"
            ]
        ), bank != current.hasBank {
            next.hasBank = bank
            changes.append(VoiceFormChange(
                id: "bank",
                labelKey: "I have a bank account",
                valueText: bank ? "YES" : "NO",
                isValueTranslatable: true
            ))
        }

        // 8. Disability
        if let disability = extractBoolean(
            in: normalized,
            positives: [
                "disability", "disabled", "handicapped", "handicap", "divyang", "wheelchair",
                "दिव्यांग", "विकलांग", "अपंग",
                "દિવ્યાંગ", "વિકલાંગ", "અપંગ"
            ]
        ), disability != current.hasDisability {
            next.hasDisability = disability
            changes.append(VoiceFormChange(
                id: "disability",
                labelKey: "I live with a disability",
                valueText: disability ? "YES" : "NO",
                isValueTranslatable: true
            ))
        }

        // 9. Daughter under 10
        if let daughter = extractBoolean(
            in: normalized,
            positives: [
                "daughter", "girl child", "baby girl", "beti", "dikri",
                "बेटी", "बालिका", "लड़की",
                "દીકરી", "બાળકી"
            ]
        ), daughter != current.hasDaughter {
            next.hasDaughter = daughter
            changes.append(VoiceFormChange(
                id: "daughter",
                labelKey: "I have a daughter under 10",
                valueText: daughter ? "YES" : "NO",
                isValueTranslatable: true
            ))
        }

        let shouldSubmit = containsAny(normalized, phrases: [
            "show matches", "show my matches", "find schemes", "search schemes", "check eligibility",
            "योजना दिखाओ", "योजनाएं दिखाओ", "योजना खोजो", "पात्रता जांचो",
            "યોજના બતાવો", "યોજનાઓ બતાવો", "યોજના શોધો"
        ])

        return VoiceFormParseResult(
            updated: next,
            changes: changes,
            detectedLanguage: detectedLanguage,
            shouldSubmitSearch: shouldSubmit
        )
    }

    // MARK: - NaturalLanguage detection

    private static func detectLanguage(for text: String) -> AppLanguage? {
        let recognizer = NLLanguageRecognizer()
        recognizer.processString(text)
        switch recognizer.dominantLanguage {
        case .hindi:
            return .hindi
        case .gujarati:
            return .gujarati
        case .english:
            return .english
        default:
            return nil
        }
    }

    // MARK: - Normalization

    private static func normalizeDigitsAndCase(_ text: String) -> String {
        var asciiDigits = ""
        asciiDigits.reserveCapacity(text.count)
        for ch in text {
            if let value = ch.wholeNumberValue, ch.isNumber, !ch.isASCII {
                asciiDigits.append(String(value))
            } else {
                asciiDigits.append(ch)
            }
        }
        return asciiDigits
            .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
            .lowercased()
            .replacingOccurrences(of: ",", with: "")
    }

    // MARK: - Extractors

    private static func extractAge(from text: String) -> Int? {
        // Look for explicit age patterns first: "age 45", "45 years", "45 yrs", "45 साल", "45 वर्ष", "45 વર્ષ", "उम्र 45"
        let explicitPatterns = [
            #"(?:age|umar|umra|उम्र|आयु|ઉંમર)\s*(?:is|है|છે|:)?\s*(\d{1,3})"#,
            #"(\d{1,3})\s*(?:years?\s*old|years?|yrs?|saal|sal|साल|वर्ष|વર્ષ)"#,
            #"(?:i am|i'm|im|main|मैं|હું)\s*(\d{1,3})\b"#
        ]
        for pattern in explicitPatterns {
            if let regex = try? NSRegularExpression(pattern: pattern, options: []),
               let match = regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
               match.numberOfRanges > 1,
               let range = Range(match.range(at: 1), in: text),
               let age = Int(text[range]),
               (1...100).contains(age) {
                return age
            }
        }

        // Check if text mentions spoken number words for common ages when "age/years/साल/વર્ષ" is present
        let hasAgeCue = containsAny(text, phrases: ["age", "year", "years", "yrs", "old", "उम्र", "साल", "वर्ष", "ઉંમર", "વર્ષ"])
        if hasAgeCue {
            for (word, num) in spokenNumbers {
                if containsWord(text, word), (1...100).contains(num) {
                    return num
                }
            }
            // Also fall back to any standalone 1..100 integer not next to "lakh" or "daughter/under"
            if let regex = try? NSRegularExpression(pattern: #"\b(\d{1,2})\b"#),
               let match = regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
               let range = Range(match.range(at: 1), in: text),
               let age = Int(text[range]),
               (1...100).contains(age) {
                return age
            }
        }
        return nil
    }

    private static func extractGender(from text: String) -> String? {
        if containsAny(text, phrases: [
            "female", "woman", "women", "lady", "mahila", "aurat", "stri",
            "महिला", "स्त्री", "औरत", "સ્ત્રી", "મહિલા"
        ]) {
            return "Female"
        }
        if containsAny(text, phrases: [
            "male", "man", "men", "gentleman", "purush", "aadmi",
            "पुरुष", "पुरूष", "आदमी", "પુરુષ"
        ]) {
            return "Male"
        }
        if containsAny(text, phrases: [
            "other gender", "transgender", "non binary", "non-binary", "अन्य लिंग", "અન્ય લિંગ"
        ]) {
            return "Other"
        }
        return nil
    }

    private static func extractOccupation(from text: String) -> String? {
        if containsAny(text, phrases: [
            "farmer", "farming", "agriculture", "kisan", "kheti",
            "किसान", "खेती", "कृषक", "ખેડૂત", "ખેતી"
        ]) {
            return "Farmer"
        }
        if containsAny(text, phrases: [
            "student", "studying", "study", "school", "college", "chhatra", "vidyarthi",
            "छात्र", "छात्रा", "विद्यार्थी", "पढ़ाई", "વિદ્યાર્થી", "અભ્યાસ"
        ]) {
            return "Student"
        }
        if containsAny(text, phrases: [
            "self employed", "self-employed", "business", "shop", "shopkeeper", "vendor", "swarojgar", "vyapar",
            "स्वरोजगार", "व्यापार", "दुकान", "व्यवसाय", "સ્વરોજગાર", "વ્યવસાય", "દુકાન", "ધંધો"
        ]) {
            return "Self-employed"
        }
        if containsAny(text, phrases: [
            "unemployed", "no job", "without job", "jobless", "berojgar",
            "बेरोजगार", "कोई काम नहीं", "બેરોજગાર", "નોકરી નથી"
        ]) {
            return "Unemployed"
        }
        if containsAny(text, phrases: [
            "salaried", "salary", "employee", "office job", "naukri", "job", "service",
            "वेतनभोगी", "नौकरी", "कर्मचारी", "પગારદાર", "નોકરી", "કર્મચારી"
        ]) {
            return "Salaried"
        }
        return nil
    }

    private static func extractIncome(from text: String) -> String? {
        // Explicit phrases first
        if containsAny(text, phrases: [
            "below 3 lakh", "less than 3 lakh", "under 3 lakh", "3 lakh se kam", "low income", "poor",
            "3 लाख से कम", "तीन लाख से कम", "कम आय",
            "3 લાખથી ઓછી", "ત્રણ લાખથી ઓછી", "ઓછી આવક"
        ]) {
            return "Below 3 lakh"
        }
        if containsAny(text, phrases: [
            "3 to 6 lakh", "3 se 6 lakh", "3 से 6 लाख", "3 થી 6 લાખ"
        ]) {
            return "3 to 6 lakh"
        }
        if containsAny(text, phrases: [
            "6 to 10 lakh", "6 se 10 lakh", "6 से 10 लाख", "6 થી 10 લાખ"
        ]) {
            return "6 to 10 lakh"
        }
        if containsAny(text, phrases: [
            "above 10 lakh", "more than 10 lakh", "over 10 lakh", "10 lakh se zyada", "10 lakh se adhik",
            "10 लाख से अधिक", "10 लाख से ज्यादा", "10 લાખથી વધુ"
        ]) {
            return "Above 10 lakh"
        }

        // Numeric lakh value: e.g., "2 lakh", "2.5 lakh", "4.5 लाख", "5 લાખ"
        let lakhPattern = #"(\d+(?:\.\d+)?)\s*(?:lakh|lac|lakhs|lacs|लाख|લાખ)"#
        if let regex = try? NSRegularExpression(pattern: lakhPattern),
           let match = regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
           let range = Range(match.range(at: 1), in: text),
           let lakhs = Double(text[range]) {
            return incomeBucket(forLakhs: lakhs)
        }

        // Spoken lakh words: e.g. "two lakh", "दो लाख", "બે લાખ"
        if containsAny(text, phrases: ["lakh", "lac", "लाख", "લાખ"]) {
            for (word, num) in spokenNumbers {
                if containsWord(text, word) {
                    return incomeBucket(forLakhs: Double(num))
                }
            }
        }

        // Raw rupee value near income keywords: e.g. "income 150000" or "200000 rupees"
        if containsAny(text, phrases: ["income", "earn", "salary", "rupees", "rs", "आय", "कमाई", "रुपये", "આવક", "રૂપિયા"]) {
            let rupeePattern = #"\b(\d{5,8})\b"#
            if let regex = try? NSRegularExpression(pattern: rupeePattern),
               let match = regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
               let range = Range(match.range(at: 1), in: text),
               let rupees = Double(text[range]) {
                return incomeBucket(forLakhs: rupees / 100_000.0)
            }
        }

        return nil
    }

    private static func incomeBucket(forLakhs lakhs: Double) -> String {
        if lakhs < 3.0 {
            return "Below 3 lakh"
        } else if lakhs <= 6.0 {
            return "3 to 6 lakh"
        } else if lakhs <= 10.0 {
            return "6 to 10 lakh"
        } else {
            return "Above 10 lakh"
        }
    }

    /// Detects whether any positive keyword appears, and checks the local clause around it for negation words.
    private static func extractBoolean(in text: String, positives: [String]) -> Bool? {
        let preNegations = [
            "no ", "not ", "don't ", "do not ", "dont ", "without ", "never ", "haven't ", "have no ",
            "नहीं ", "ना ", "बिना ", "बगैर ", "कोई नहीं",
            "નથી ", "ના ", "વગર "
        ]
        let postNegations = [
            "नहीं", "ना ", "નથી", "none", "not available", "nahi"
        ]
        let clauseSeparators = [",", ".", ";", " and ", " with ", " but ", " और ", " लेकिन ", " અને ", " પણ "]

        for phrase in positives {
            guard let range = matchRange(of: phrase, in: text) else { continue }

            // Check up to 24 chars BEFORE the matched phrase, trimmed at the nearest clause separator.
            let preStart = text.index(range.lowerBound, offsetBy: -24, limitedBy: text.startIndex) ?? text.startIndex
            var preWindow = String(text[preStart..<range.lowerBound])
            for sep in clauseSeparators {
                if let sepRange = preWindow.range(of: sep, options: .backwards) {
                    preWindow = String(preWindow[sepRange.upperBound...])
                }
            }
            if preNegations.contains(where: { preWindow.contains($0) }) {
                return false
            }

            // Check up to 16 chars AFTER the matched phrase, trimmed at the nearest clause separator.
            let postEnd = text.index(range.upperBound, offsetBy: 16, limitedBy: text.endIndex) ?? text.endIndex
            var postWindow = String(text[range.upperBound..<postEnd])
            for sep in clauseSeparators {
                if let sepRange = postWindow.range(of: sep) {
                    postWindow = String(postWindow[..<sepRange.lowerBound])
                }
            }
            if postNegations.contains(where: { postWindow.contains($0) }) {
                return false
            }

            return true
        }
        return nil
    }

    // MARK: - Helpers

    private static func containsAny(_ text: String, phrases: [String]) -> Bool {
        phrases.contains { matchRange(of: $0, in: text) != nil }
    }

    private static func containsWord(_ text: String, _ word: String) -> Bool {
        matchRange(of: word, in: text) != nil
    }

    private static func matchRange(of phrase: String, in text: String) -> Range<String.Index>? {
        let isASCIIPhrase = phrase.allSatisfy { $0.isASCII }
        if isASCIIPhrase {
            let escaped = NSRegularExpression.escapedPattern(for: phrase)
            let pattern = #"(?:^|\W)("# + escaped + #")(?:$|\W)"#
            if let regex = try? NSRegularExpression(pattern: pattern),
               let match = regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
               match.numberOfRanges > 1,
               let range = Range(match.range(at: 1), in: text) {
                return range
            }
            return nil
        } else {
            return text.range(of: phrase)
        }
    }

    private static let spokenNumbers: [String: Int] = [
        "one": 1, "two": 2, "three": 3, "four": 4, "five": 5, "six": 6, "seven": 7, "eight": 8, "nine": 9, "ten": 10,
        "eleven": 11, "twelve": 12, "fifteen": 15, "eighteen": 18, "twenty": 20, "twenty five": 25, "thirty": 30,
        "thirty five": 35, "forty": 40, "forty five": 45, "fifty": 50, "fifty five": 55, "sixty": 60, "sixty five": 65,
        "seventy": 70, "seventy five": 75, "eighty": 80,
        "एक": 1, "दो": 2, "तीन": 3, "चार": 4, "पांच": 5, "पाँच": 5, "छह": 6, "सात": 7, "आठ": 8, "नौ": 9, "दस": 10,
        "बीस": 20, "पच्चीस": 25, "तीस": 30, "चालीस": 40, "पचास": 50, "साठ": 60, "सत्तर": 70, "अस्सी": 80,
        "એક": 1, "બે": 2, "ત્રણ": 3, "ચાર": 4, "પાંચ": 5, "છ": 6, "સાત": 7, "આઠ": 8, "નવ": 9, "દસ": 10,
        "વીસ": 20, "પચીસ": 25, "ત્રીસ": 30, "ચાલીસ": 40, "પચાસ": 50, "સાઠ": 60, "સિત્તેર": 70, "એંસી": 80
    ]
}

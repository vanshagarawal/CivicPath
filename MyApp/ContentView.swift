import SwiftUI

struct ContentView: View {
    @State var showSplash: Bool = true
    @State var selectedTab: Int = 1   // 0 Schemes, 1 Eligibility, 2 Saved, 3 Help Desk

    @State var currentScreen: String = "form"
    @State var score: Int = 0

    @State var age: Int = 30
    @State var gender: String = "Female"
    @State var occupation: String = "Farmer"
    @State var income: String = "Below 3 lakh"

    @State var ownsLand: Bool = false
    @State var hasBank: Bool = false
    @State var hasDisability: Bool = false
    @State var isWidow: Bool = false
    @State var hasDaughter: Bool = false

    // Scheme id -> reason it matched. Filled in by findMatches()
    @State var matchReasons: [String: String] = [:]
    @State var selectedScheme: Scheme? = nil

    // Voice input (speech-to-text) & read-aloud (text-to-speech)
    @State var readAloud = ReadAloudManager()
    @State var voiceInput = VoiceInputManager()
    @State var voiceFormChanges: [VoiceFormChange] = []
    @State var voiceStatusMessage: String? = nil

    // Remembers the chosen language even after the app is closed
    @AppStorage("appLanguage") var languageCode: String = "en"

    // Ids of saved schemes, joined with commas (see SavedScreen.swift)
    @AppStorage("savedSchemeIDs") var savedRaw: String = ""

    var language: AppLanguage {
        AppLanguage(rawValue: languageCode) ?? .english
    }

    var body: some View {
        ZStack {
            if showSplash {
                SplashView {
                    withAnimation(.easeInOut(duration: 0.7)) {
                        showSplash = false
                    }
                }
                .transition(.opacity.combined(with: .scale(scale: 1.2)))
            } else {
                mainContent
                    .transition(.opacity)
            }
        }
        .environment(\.appLanguage, language)
        .environment(\.readAloud, readAloud)
        .environment(\.voiceInput, voiceInput)
        .onAppear(perform: recoverSavedSchemes)
        .preferredColorScheme(.light)
        .onChange(of: selectedTab) { _, _ in
            voiceInput.stopListening(notifyFinal: false)
            readAloud.stop()
        }
        .onChange(of: currentScreen) { _, _ in
            voiceInput.stopListening(notifyFinal: false)
            readAloud.stop()
        }
        .onChange(of: languageCode) { _, _ in
            voiceInput.stopListening(notifyFinal: false)
            readAloud.stop()
        }
        .fullScreenCover(item: $selectedScheme) { scheme in
            SchemeDetailView(
                scheme: scheme,
                reason: matchReasons[scheme.id] ?? "",
                languageCode: $languageCode,
                onSelectTab: { tab in
                    selectedScheme = nil
                    if tab != 0 {
                        selectedTab = tab
                        currentScreen = "form"
                    }
                },
                isSaved: savedIDs.contains(scheme.id),
                onToggleSave: {
                    if savedIDs.contains(scheme.id) {
                        unsaveScheme(scheme.id)
                    } else {
                        // Save it, close the detail screen and go to the Saved tab
                        saveScheme(scheme.id)
                        selectedScheme = nil
                        selectedTab = 2
                        currentScreen = "form"
                    }
                }
            )
            .environment(\.appLanguage, language)
            .environment(\.readAloud, readAloud)
            .environment(\.voiceInput, voiceInput)
            .preferredColorScheme(.light)
        }
    }

    // Recover the active profile bookmarks from the previous upgrade without changing its data.
    func recoverSavedSchemes() {
        guard !UserDefaults.standard.bool(forKey: "restoredOriginalUIBookmarks") else { return }
        let url = URL.applicationSupportDirectory.appending(path: "civicpath-v2.json")
        if let data = try? Data(contentsOf: url),
           let root = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any],
           let selected = root["selected"] as? String,
           let people = root["members"] as? [[String: Any]],
           let person = people.first(where: { ($0["id"] as? String) == selected }),
           let saved = person["saved"] as? [String] {
            var ids = savedRaw.split(separator: ",").map(String.init)
            for id in saved where allSchemes.contains(where: { $0.id == id }) && !ids.contains(id) {
                ids.append(id)
            }
            savedRaw = ids.joined(separator: ",")
        }
        UserDefaults.standard.set(true, forKey: "restoredOriginalUIBookmarks")
    }

    // The form / results screens (shown after the launch screen)
    var mainContent: some View {
        ZStack {
            ThemeBackground()

            if currentScreen == "form" {
                formScreen
                    .transition(.asymmetric(
                        insertion: .move(edge: .leading).combined(with: .opacity),
                        removal: .move(edge: .leading).combined(with: .opacity)
                    ))
            } else {
                resultsScreen
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .move(edge: .trailing).combined(with: .opacity)
                    ))
            }
        }
        .animation(.easeInOut(duration: 0.45), value: currentScreen)
    }

    // MARK: - Form screen (Stitch design)

    var formScreen: some View {
        VStack(spacing: 0) {
            AppTopBar(code: $languageCode)

            if selectedTab == 1 {
                formContent
            } else if selectedTab == 0 {
                SchemesView(
                    code: $languageCode,
                    matchedIDs: Set(matchReasons.keys),
                    onSelect: { scheme in
                        selectedScheme = scheme
                    },
                    onHelp: {
                        selectedTab = 3
                    }
                )
            } else if selectedTab == 2 {
                SavedView(
                    code: $languageCode,
                    savedIDs: savedIDs,
                    matchedIDs: Set(matchReasons.keys),
                    onSelect: { scheme in
                        selectedScheme = scheme
                    },
                    onRemove: { id in
                        unsaveScheme(id)
                    },
                    onBrowse: {
                        selectedTab = 0
                    }
                )
            } else {
                HelpDeskView(code: $languageCode) {
                    selectedTab = 1
                }
            }

            NowSpeakingBar(readAloud: readAloud)
                .animation(.spring(response: 0.35, dampingFraction: 0.85), value: readAloud.isSpeaking)

            BottomNavBar(selected: $selectedTab)
        }
    }

    var formContent: some View {
        ScrollView {
            VStack(spacing: 16) {
                LanguageSwitcher(code: $languageCode)
                    .padding(.top, 4)
                    .appear(delay: 0.0)

                IntroCard(
                    symbol: "building.columns.fill",
                    eyebrow: language.t("PERSONALISE YOUR SEARCH"),
                    title: language.t("Find schemes to explore"),
                    subtitle: language.t("Tell us a little about your household."),
                    readAloudID: "form-intro",
                    readAloudText: formIntroReadAloudText
                )
                .appear(delay: 0.04)

                VoiceFillCard(
                    voiceInput: voiceInput,
                    readAloud: readAloud,
                    lastChanges: voiceFormChanges,
                    statusMessage: voiceStatusMessage,
                    onTapMic: toggleFormVoiceInput,
                    onReadSummary: {
                        readAloud.speak(
                            text: formAnswersSummaryText,
                            title: language.t("Your answers"),
                            id: "form-summary",
                            language: language
                        )
                    }
                )
                .appear(delay: 0.06)

                AgeStepperCard(age: $age)
                    .appear(delay: 0.08)

                VStack(spacing: 12) {
                    CycleCard(
                        symbol: "person",
                        title: language.t("Gender"),
                        value: language.t(gender)
                    ) {
                        if gender == "Female" {
                            gender = "Male"
                        } else if gender == "Male" {
                            gender = "Other"
                        } else {
                            gender = "Female"
                        }
                    }
                    .appear(delay: 0.14)

                    CycleCard(
                        symbol: "briefcase",
                        title: language.t("Primary occupation"),
                        value: language.t(occupation)
                    ) {
                        if occupation == "Farmer" {
                            occupation = "Student"
                        } else if occupation == "Student" {
                            occupation = "Salaried"
                        } else if occupation == "Salaried" {
                            occupation = "Self-employed"
                        } else if occupation == "Self-employed" {
                            occupation = "Unemployed"
                        } else {
                            occupation = "Farmer"
                        }
                    }
                    .appear(delay: 0.20)

                    CycleCard(
                        symbol: "wallet.pass",
                        title: language.t("Annual family income"),
                        note: language.t("Combined income of earning family members."),
                        value: language.t(income)
                    ) {
                        if income == "Below 3 lakh" {
                            income = "3 to 6 lakh"
                        } else if income == "3 to 6 lakh" {
                            income = "6 to 10 lakh"
                        } else if income == "6 to 10 lakh" {
                            income = "Above 10 lakh"
                        } else {
                            income = "Below 3 lakh"
                        }
                    }
                    .appear(delay: 0.26)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(language.t("A few more details"))
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(Theme.deep)

                    Text(language.t("Slide each switch to YES or NO."))
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Theme.muted)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 4)
                .padding(.top, 8)
                .appear(delay: 0.32)

                VStack(spacing: 0) {
                    ToggleRow(symbol: "leaf", title: language.t("I own agricultural land"), isOn: $ownsLand)
                    RowDivider()
                    ToggleRow(symbol: "building.columns", title: language.t("I have a bank account"), isOn: $hasBank)
                    RowDivider()
                    ToggleRow(symbol: "figure.roll", title: language.t("I live with a disability"), isOn: $hasDisability)
                    RowDivider()
                    ToggleRow(symbol: "heart", title: language.t("I am a widow"), isOn: $isWidow)
                    RowDivider()
                    ToggleRow(symbol: "figure.and.child.holdinghands", title: language.t("I have a daughter under 10"), isOn: $hasDaughter)
                }
                .themeCard()
                .appear(delay: 0.38)

                VStack(spacing: 12) {
                    PrimaryButton(title: language.t("Show my potential matches")) {
                        findMatches()
                    }

                    SecondaryButton(
                        title: language.t(readAloud.isSpeakingItem("form-summary") ? "Stop reading" : "Read my answers aloud"),
                        symbol: readAloud.isSpeakingItem("form-summary") ? "stop.fill" : "speaker.wave.2.fill"
                    ) {
                        readAloud.toggleSpeak(
                            text: formAnswersSummaryText,
                            title: language.t("Your answers"),
                            id: "form-summary",
                            language: language
                        )
                    }

                    HStack(spacing: 6) {
                        Image(systemName: "lock")
                            .font(.system(size: 13))

                        Text(language.t("Your answers are not saved."))
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundStyle(Theme.muted)
                }
                .padding(.top, 8)
                .appear(delay: 0.44)
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 24)
        }
        .scrollIndicators(.hidden)
    }

    // MARK: - Voice form helpers

    var formIntroReadAloudText: String {
        [
            language.t("Find schemes to explore"),
            language.t("Tell us a little about your household."),
            language.t("You can tap the microphone to speak your age, gender, occupation, income, and household details, or adjust each card below.")
        ].joined(separator: ". ")
    }

    var formAnswersSummaryText: String {
        var parts: [String] = [
            language.t("Age") + ": " + String(age),
            language.t("Gender") + ": " + language.t(gender),
            language.t("Primary occupation") + ": " + language.t(occupation),
            language.t("Annual family income") + ": " + language.t(income),
            language.t("I own agricultural land") + ": " + language.t(ownsLand ? "YES" : "NO"),
            language.t("I have a bank account") + ": " + language.t(hasBank ? "YES" : "NO"),
            language.t("I live with a disability") + ": " + language.t(hasDisability ? "YES" : "NO"),
            language.t("I am a widow") + ": " + language.t(isWidow ? "YES" : "NO"),
            language.t("I have a daughter under 10") + ": " + language.t(hasDaughter ? "YES" : "NO")
        ]
        if let first = parts.first {
            parts[0] = language.t("Your current answers are") + ". " + first
        }
        return parts.joined(separator: ". ")
    }

    func toggleFormVoiceInput() {
        voiceStatusMessage = nil
        voiceInput.toggleListening(
            targetID: "eligibility-form",
            language: language,
            readAloud: readAloud
        ) { text, isFinal in
            if isFinal {
                applyVoiceFormTranscript(text)
            }
        }
    }

    func applyVoiceFormTranscript(_ text: String) {
        let snapshot = VoiceFormSnapshot(
            age: age,
            gender: gender,
            occupation: occupation,
            income: income,
            ownsLand: ownsLand,
            hasBank: hasBank,
            hasDisability: hasDisability,
            isWidow: isWidow,
            hasDaughter: hasDaughter
        )

        let result = VoiceFormParser.parse(text, current: snapshot)

        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            age = result.updated.age
            gender = result.updated.gender
            occupation = result.updated.occupation
            income = result.updated.income
            ownsLand = result.updated.ownsLand
            hasBank = result.updated.hasBank
            hasDisability = result.updated.hasDisability
            isWidow = result.updated.isWidow
            hasDaughter = result.updated.hasDaughter
            voiceFormChanges = result.changes
        }

        if result.changes.isEmpty && !result.shouldSubmitSearch {
            voiceStatusMessage = language.t("No form fields matched. Try saying your age, job, or income.")
        } else if !result.changes.isEmpty {
            voiceStatusMessage = nil
            let spokenSummary = result.changes.map { change in
                let value = change.isValueTranslatable ? language.t(change.valueText) : change.valueText
                return language.t(change.labelKey) + " " + value
            }.joined(separator: ", ")
            readAloud.speak(
                text: language.t("Updated from your voice:") + " " + spokenSummary,
                title: language.t("Voice update"),
                id: "voice-confirmation",
                language: language
            )
        }

        if result.shouldSubmitSearch {
            findMatches()
        }
    }

    // MARK: - Matching rules (unchanged)

    // Checks every rule and remembers WHY each scheme matched
    func findMatches() {
        var found: [String: String] = [:]

        let incomeIsLow: Bool =
            income == "Below 3 lakh" || income == "3 to 6 lakh"

        if incomeIsLow {
            found["pmjay"] = "Your selected income range makes this worth checking."
            found["pmay"] = "Your selected income range makes this worth checking."
        }

        if gender == "Female" && incomeIsLow {
            found["ujjwala"] = "You selected Female and a lower income range."
        }

        if hasBank == false {
            found["jandhan"] = "You indicated that you do not have a bank account."
        }

        if income != "Above 10 lakh" {
            found["suryaghar"] = "Your selected income range makes this worth checking."
        }

        if occupation == "Student" && age <= 18 && income == "Below 3 lakh" {
            found["nmms"] = "You selected Student, age 18 or under, and the lowest income range."
        }

        if ownsLand && occupation == "Farmer" {
            found["kisan"] = "You selected Farmer and indicated that you own agricultural land."
        }

        if hasDaughter {
            found["sukanya"] = "You indicated that you have a daughter under 10."
        }

        if isWidow && age >= 40 && incomeIsLow {
            found["widow"] = "You selected Widow, age 40 or above, and a lower income range."
        }

        if hasDisability && incomeIsLow {
            found["disability"] = "You indicated a disability and selected a lower income range."
        }

        if occupation == "Self-employed" {
            found["mudra"] = "You selected Self-employed."
        }

        if hasBank && age >= 18 && age <= 40 {
            found["apy"] = "You have a bank account and are between 18 and 40."
        }

        matchReasons = found
        score = found.count
        currentScreen = "results"
    }
}

#Preview {
   ContentView()
}

import SwiftUI

extension ContentView {

    // Every scheme that findMatches() marked as a match, in list order
    var matchedSchemes: [Scheme] {
        allSchemes.filter { matchReasons[$0.id] != nil }
    }

    // On the results / empty screens the "Schemes" tab is highlighted.
    // Tapping another tab goes back to the form screen on that tab.
    var resultsTabBinding: Binding<Int> {
        Binding(
            get: { 0 },
            set: { tab in
                if tab != 0 {
                    selectedTab = tab
                    currentScreen = "form"
                }
            }
        )
    }

    var resultsScreen: some View {
        VStack(spacing: 0) {
            AppTopBar(code: $languageCode)

            if score == 0 {
                emptyContent
            } else {
                resultsContent
            }

            NowSpeakingBar(readAloud: readAloud)
                .animation(.spring(response: 0.35, dampingFraction: 0.85), value: readAloud.isSpeaking)

            BottomNavBar(selected: resultsTabBinding, showPill: score == 0)
        }
    }

    var resultsReadAloudText: String {
        let header = String(score) + " " + language.t("schemes matched") + ". "
            + language.t("These are suggestions based on your answers. Check each scheme's official rules to confirm eligibility.")
        let list = matchedSchemes.map { scheme in
            let reason = matchReasons[scheme.id].map { language.t($0) } ?? ""
            return language.t(scheme.name) + ". " + language.t(scheme.about) + (reason.isEmpty ? "" : " " + reason)
        }.joined(separator: ". ")
        return header + ". " + list
    }

    // MARK: - Results (1 or more matches)

    var resultsContent: some View {
        ScrollView {
            VStack(spacing: 16) {
                LanguageChips(code: $languageCode)
                    .appear(delay: 0.0)

                ResultsHeaderCard(count: score, readAloudText: resultsReadAloudText)
                    .appear(delay: 0.05)

                // Each card slides in one after the other
                VStack(spacing: 12) {
                    ForEach(Array(matchedSchemes.enumerated()), id: \.element.id) { index, scheme in
                        ResultCard(scheme: scheme, reason: matchReasons[scheme.id] ?? "") {
                            selectedScheme = scheme
                        }
                        .appear(delay: 0.12 + Double(index) * 0.1)
                    }
                }

                PrimaryButton(title: language.t("Start a new search"), symbol: "arrow.left") {
                    startNewSearch()
                }
                .padding(.top, 4)
                .appear(delay: 0.2 + Double(matchedSchemes.count) * 0.1)
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 24)
        }
        .scrollIndicators(.hidden)
    }

    // MARK: - Empty state (0 matches)

    var emptyContent: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(spacing: 20) {
                    CompactLanguageBar(code: $languageCode)
                        .appear(delay: 0.0)

                    Spacer(minLength: 0)

                    EmptyHeroCard()
                        .appear(delay: 0.08)

                    VStack(spacing: 12) {
                        PrimaryButton(title: language.t("Start a new search"), symbol: "arrow.left") {
                            startNewSearch()
                        }

                        SecondaryButton(title: language.t("Help Desk & FAQ"), symbol: "headphones") {
                            selectedTab = 3
                            currentScreen = "form"
                        }
                    }
                    .appear(delay: 0.2)

                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 24)
                .frame(minHeight: proxy.size.height)
            }
            .scrollIndicators(.hidden)
        }
    }

    func startNewSearch() {
        score = 0
        matchReasons = [:]
        selectedTab = 1
        currentScreen = "form"
    }
}

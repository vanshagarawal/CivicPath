import SwiftUI

// MARK: - Top bar with a back arrow

struct DetailTopBar: View {
    @Binding var code: String
    let onBack: () -> Void
    let isSaved: Bool
    let onSave: () -> Void
    @Environment(\.appLanguage) var lang

    var nextLanguage: AppLanguage {
        let all = AppLanguage.allCases
        let index = all.firstIndex(where: { $0.rawValue == code }) ?? 0
        return all[(index + 1) % all.count]
    }

    var body: some View {
        HStack {
            HStack(spacing: 8) {
                Button(action: onBack) {
                    Image(systemName: "arrow.left")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundStyle(Theme.primary)
                        .frame(width: 40, height: 40)
                        .contentShape(Circle())
                }
                .buttonStyle(BouncyButtonStyle())
                .padding(.leading, -8)

                HStack(spacing: 6) {
                    Image(systemName: "building.columns")
                        .font(.system(size: 17))
                        .foregroundStyle(Theme.primary)

                    Text(lang.t("Scheme Detail"))
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(Theme.primary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }

            Spacer(minLength: 8)

            // Save / unsave this scheme
            Button(action: onSave) {
                Image(systemName: isSaved ? "bookmark.fill" : "bookmark")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(Theme.primary)
                    .frame(width: 40, height: 40)
                    .contentShape(Circle())
            }
            .buttonStyle(BouncyButtonStyle())
            .sensoryFeedback(.success, trigger: isSaved)

            Button {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                    code = nextLanguage.rawValue
                }
            } label: {
                Text(nextLanguage.label)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Theme.onSurface)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 5)
                    .background(Color.white, in: Capsule())
                    .overlay(Capsule().stroke(Theme.primaryContainer.opacity(0.2), lineWidth: 1))
            }
            .buttonStyle(BouncyButtonStyle())
            .sensoryFeedback(.selection, trigger: code)
        }
        .padding(.horizontal, 20)
        .frame(height: 56)
        .background(Color.white.ignoresSafeArea(edges: .top))
        .shadow(color: Color.black.opacity(0.06), radius: 3, x: 0, y: 1)
    }
}

// MARK: - Scheme detail screen

struct SchemeDetailView: View {
    let scheme: Scheme
    let reason: String
    @Binding var languageCode: String
    let onSelectTab: (Int) -> Void
    let isSaved: Bool
    let onToggleSave: () -> Void

    @Environment(\.dismiss) var dismiss
    @Environment(\.openURL) var openURL
    @Environment(\.appLanguage) var lang
    @Environment(\.readAloud) var readAloud
    @AppStorage("documentReadiness") private var readinessData: Data = Data()
    var ready: Set<String> {
        get {
            let all = (try? JSONDecoder().decode([String: Set<String>].self, from: readinessData)) ?? [:]
            return (all[scheme.id] ?? []).intersection(scheme.documents)
        }
        nonmutating set {
            var all = (try? JSONDecoder().decode([String: Set<String>].self, from: readinessData)) ?? [:]
            all[scheme.id] = newValue
            if let data = try? JSONEncoder().encode(all) { readinessData = data }
        }
    }
    @State private var scanDoc = ""
    @State private var showScan = false

    var fullSchemeSpeechText: String {
        var parts: [String] = [
            lang.t(scheme.name),
            lang.t(scheme.category),
            lang.t(scheme.about)
        ]
        if let label = scheme.highlightLabel, let value = scheme.highlightValue {
            parts.append(lang.t(label) + ": " + value)
        }
        if !reason.isEmpty {
            parts.append(lang.t("Why this showed up") + ". " + lang.t(reason))
        }
        if !scheme.benefits.isEmpty {
            parts.append(lang.t("Benefits") + ". " + scheme.benefits.map { lang.t($0) }.joined(separator: ". "))
        }
        if !scheme.documents.isEmpty {
            parts.append(lang.t("Documents checklist") + ". " + scheme.documents.map { lang.t($0) }.joined(separator: ", "))
        }
        return parts.joined(separator: ". ")
    }

    var progress: Double {
        if scheme.documents.isEmpty { return 0 }
        return Double(ready.count) / Double(scheme.documents.count)
    }

    // The "Schemes" tab is highlighted. Tapping a tab tells ContentView.
    var tabBinding: Binding<Int> {
        Binding(
            get: { 0 },
            set: { tab in onSelectTab(tab) }
        )
    }

    var body: some View {
        ZStack {
            ThemeBackground()

            VStack(spacing: 0) {
                DetailTopBar(
                    code: $languageCode,
                    onBack: { dismiss() },
                    isSaved: isSaved,
                    onSave: onToggleSave
                )

                ScrollView {
                    VStack(spacing: 16) {
                        heroCard
                            .appear(delay: 0.0)

                        // Only shown when the scheme came from the form results
                        if !reason.isEmpty {
                            whyCard
                                .appear(delay: 0.07)
                        }

                        benefitsCard
                            .appear(delay: 0.14)

                        documentsCard
                            .appear(delay: 0.21)

                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: "info.circle")
                                .font(.system(size: 16))

                            Text(lang.t("Typical documents. Rules can change, so confirm everything on the official website."))
                                .font(.system(size: 13, weight: .medium))
                                .lineSpacing(3)
                                .multilineTextAlignment(.leading)
                        }
                        .foregroundStyle(Theme.muted)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 4)
                        .appear(delay: 0.28)

                        VStack(spacing: 12) {
                            PrimaryButton(
                                title: lang.t("Open official website"),
                                symbol: "arrow.up.right.square"
                            ) {
                                if let url = URL(string: scheme.website) {
                                    openURL(url)
                                }
                            }

                            SecondaryButton(
                                title: lang.t(isSaved ? "Remove from saved" : "Save this scheme"),
                                symbol: isSaved ? "bookmark.fill" : "bookmark"
                            ) {
                                onToggleSave()
                            }

                            SecondaryButton(title: lang.t("Back to schemes list")) {
                                dismiss()
                            }
                        }
                        .appear(delay: 0.34)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 24)
                }
                .scrollIndicators(.hidden)

                NowSpeakingBar(readAloud: readAloud)
                    .animation(.spring(response: 0.35, dampingFraction: 0.85), value: readAloud.isSpeaking)

                BottomNavBar(selected: tabBinding)
            }
        }
        .sheet(isPresented: $showScan) {
            DocumentScanSheet(docName: scanDoc) {
                ready.insert(scanDoc)
            }
            .environment(\.appLanguage, lang)
        }
        .onChange(of: languageCode) { _, _ in
            readAloud.stop()
        }
        .onDisappear {
            readAloud.stop()
        }
    }

    // MARK: - Hero card

    var heroCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                IconTile(symbol: schemeSymbol(scheme.id), size: 44, iconSize: 24)

                Spacer(minLength: 8)

                HStack(spacing: 6) {
                    Text(lang.t(scheme.category))
                        .font(.system(size: 11, weight: .bold))
                        .tracking(1)
                        .textCase(.uppercase)
                        .foregroundStyle(Theme.primaryContainer)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(Theme.surfaceLow, in: Capsule())

                    HStack(spacing: 4) {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 12))

                        Text(lang.t("Central Govt"))
                            .font(.system(size: 11, weight: .bold))
                    }
                    .foregroundStyle(Theme.goldText)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 3)
                    .background(Theme.goldFill, in: Capsule())
                    .overlay(Capsule().stroke(Theme.gold, lineWidth: 1))
                }
                .fixedSize()
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .top, spacing: 8) {
                    Text(lang.t(scheme.name))
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(Theme.primary)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    ReadAloudButton(
                        id: "detail-all-\(scheme.id)",
                        title: lang.t(scheme.name),
                        textToSpeak: fullSchemeSpeechText,
                        style: .pill
                    )
                }

                Text(lang.t(scheme.about))
                    .font(.system(size: 15, weight: .regular))
                    .foregroundStyle(Theme.onSurfaceVariant)
                    .lineSpacing(4)
                    .multilineTextAlignment(.leading)
                    .padding(.top, 2)
            }

            // Highlight row (only for schemes that have one)
            if let label = scheme.highlightLabel, let value = scheme.highlightValue {
                Rectangle()
                    .fill(Theme.outlineVariant.opacity(0.3))
                    .frame(height: 1)

                HStack {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(lang.t(label))
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(Theme.onSurfaceVariant)

                        Text(value)
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(Theme.primary)
                    }

                    Spacer(minLength: 8)

                    if let badge = scheme.highlightBadge {
                        HStack(spacing: 4) {
                            Image(systemName: "person.crop.circle.badge.checkmark")
                                .font(.system(size: 14))

                            Text(lang.t(badge))
                                .font(.system(size: 12, weight: .semibold))
                        }
                        .foregroundStyle(Theme.primaryContainer)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Theme.blush, in: Capsule())
                    }
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .themeCard(border: 0.15, shadow: 0.08)
    }

    // MARK: - Why this showed up

    var whyCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                sectionHeader(symbol: "lightbulb", title: lang.t("Why this showed up"))
                Spacer(minLength: 8)
                ReadAloudButton(
                    id: "detail-why-\(scheme.id)",
                    title: lang.t("Why this showed up"),
                    textToSpeak: lang.t("Why this showed up") + ". " + lang.t(reason),
                    style: .iconOnly
                )
            }

            Text(lang.t(reason))
                .font(.system(size: 15, weight: .regular))
                .foregroundStyle(Theme.onSurfaceVariant)
                .lineSpacing(4)
                .multilineTextAlignment(.leading)
                .padding(.leading, 4)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .themeCard(border: 0.15, shadow: 0.08)
    }

    // MARK: - Benefits

    var benefitsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                sectionHeader(symbol: "checkmark.seal", title: lang.t("Benefits"))
                Spacer(minLength: 8)
                ReadAloudButton(
                    id: "detail-benefits-\(scheme.id)",
                    title: lang.t("Benefits"),
                    textToSpeak: lang.t("Benefits") + ". " + scheme.benefits.map { lang.t($0) }.joined(separator: ". "),
                    style: .iconOnly
                )
            }

            VStack(alignment: .leading, spacing: 12) {
                ForEach(scheme.benefits, id: \.self) { benefit in
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 20))
                            .foregroundStyle(Theme.primaryContainer)

                        Text(lang.t(benefit))
                            .font(.system(size: 15, weight: .regular))
                            .foregroundStyle(Theme.onSurface)
                            .lineSpacing(2)
                            .multilineTextAlignment(.leading)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            .padding(.top, 2)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .themeCard(border: 0.15, shadow: 0.08)
    }

    // MARK: - Documents checklist

    var documentsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                sectionHeader(
                    symbol: "doc.text",
                    title: lang.t("Documents checklist"),
                    subtitle: lang.t("Readiness check")
                )

                Spacer(minLength: 8)

                Text(String(ready.count) + " / " + String(scheme.documents.count) + " " + lang.t("ready"))
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Theme.primaryContainer)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Theme.surfaceLow, in: Capsule())
                    .fixedSize()
                    .contentTransition(.numericText())

                ReadAloudButton(
                    id: "detail-docs-\(scheme.id)",
                    title: lang.t("Documents checklist"),
                    textToSpeak: lang.t("Documents checklist") + ". " + scheme.documents.map { lang.t($0) }.joined(separator: ", "),
                    style: .iconOnly
                )
            }

            // Progress bar
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Theme.surfaceHigh)

                    Capsule()
                        .fill(Theme.primaryContainer)
                        .frame(width: proxy.size.width * progress)
                }
            }
            .frame(height: 8)
            .animation(.spring(response: 0.4, dampingFraction: 0.8), value: progress)

            VStack(spacing: 6) {
                ForEach(scheme.documents, id: \.self) { doc in
                    HStack(spacing: 6) {
                        documentRow(doc)
                        if DocumentChecker.kind(for: doc) != nil {
                            Button {
                                scanDoc = doc
                                showScan = true
                            } label: {
                                Image(systemName: "doc.viewfinder")
                                    .font(.system(size: 20))
                                    .foregroundStyle(Theme.primaryContainer)
                                    .frame(width: 44, height: 44)
                                    .background(Theme.blush, in: Circle())
                            }
                            .buttonStyle(BouncyButtonStyle())
                        }
                    }
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .themeCard(border: 0.15, shadow: 0.08)
    }

    func documentRow(_ doc: String) -> some View {
        let isReady = ready.contains(doc)

        return Button {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                if isReady {
                    ready.remove(doc)
                } else {
                    ready.insert(doc)
                }
            }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: isReady ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22))
                    .foregroundStyle(isReady ? Theme.primaryContainer : Theme.outline)
                    .frame(width: 28, height: 28)

                Text(lang.t(doc))
                    .font(.system(size: 15, weight: isReady ? .medium : .regular))
                    .strikethrough(isReady)
                    .foregroundStyle(isReady ? Theme.onSurfaceVariant : Theme.onSurface)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 8)
            .frame(minHeight: 48)
            .background(
                isReady ? Theme.surfaceLow.opacity(0.5) : Color.clear,
                in: RoundedRectangle(cornerRadius: 12, style: .continuous)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.selection, trigger: isReady)
    }

    // MARK: - Small helper

    func sectionHeader(symbol: String, title: String, subtitle: String? = nil) -> some View {
        HStack(spacing: 12) {
            IconTile(symbol: symbol, size: 40, iconSize: 20)

            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Theme.onSurface)

                if let subtitle {
                    Text(subtitle)
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(Theme.onSurfaceVariant)
                }
            }
        }
    }
}

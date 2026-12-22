import SwiftUI

// MARK: - Expandable row (used for FAQ and the document guide)

struct AccordionRow<Content: View>: View {
    var symbol: String? = nil
    let title: String
    let isOpen: Bool
    let onTap: () -> Void
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(action: onTap) {
                HStack(spacing: 12) {
                    if let symbol {
                        IconTile(symbol: symbol, size: 36, iconSize: 18)
                    }

                    Text(title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    Image(systemName: "chevron.down")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Theme.primaryContainer)
                        .rotationEffect(.degrees(isOpen ? 180 : 0))
                }
                .padding(14)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if isOpen {
                content()
                    .padding(.horizontal, 14)
                    .padding(.bottom, 14)
                    .padding(.leading, symbol == nil ? 0 : 48)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .clipped()
        .sensoryFeedback(.selection, trigger: isOpen)
    }
}

// MARK: - Help Desk screen

struct HelpDeskView: View {
    @Binding var code: String
    let onFindSchemes: () -> Void

    @Environment(\.appLanguage) var lang
    @State private var openFAQ: String? = nil
    @State private var openDoc: String? = nil

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                LanguageSwitcher(code: $code)
                    .padding(.top, 4)
                    .appear(delay: 0.0)

                IntroCard(
                    symbol: "headphones",
                    eyebrow: lang.t("HELP DESK"),
                    title: lang.t("How can we help?"),
                    subtitle: lang.t("Answers, tips and places to get help with schemes."),
                    readAloudID: "help-intro",
                    readAloudText: lang.t("How can we help?") + ". " + lang.t("Answers, tips and places to get help with schemes.")
                )
                .appear(delay: 0.04)

                scamBanner
                    .appear(delay: 0.08)

                faqCard
                    .appear(delay: 0.12)

                placesCard
                    .appear(delay: 0.16)

                documentsCard
                    .appear(delay: 0.20)

                glossaryCard
                    .appear(delay: 0.24)

                findSchemesCard
                    .appear(delay: 0.28)

                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "info.circle")
                        .font(.system(size: 16))

                    Text(lang.t("Help Desk information is general. Rules and offices can differ by state."))
                        .font(.system(size: 13, weight: .medium))
                        .lineSpacing(3)
                        .multilineTextAlignment(.leading)
                }
                .foregroundStyle(Theme.muted)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 4)
                .appear(delay: 0.32)
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 24)
        }
        .scrollIndicators(.hidden)
    }

    // MARK: - Scam warning

    var scamBanner: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "exclamationmark.shield")
                    .font(.system(size: 20, weight: .semibold))

                Text(lang.t("Stay safe from scams"))
                    .font(.system(size: 17, weight: .bold))

                Spacer(minLength: 4)

                ReadAloudButton(
                    id: "help-scam",
                    title: lang.t("Stay safe from scams"),
                    textToSpeak: lang.t("Stay safe from scams") + ". " + scamTips.map { lang.t($0) }.joined(separator: ". "),
                    style: .pill
                )
            }
            .foregroundStyle(Theme.goldText)

            VStack(alignment: .leading, spacing: 8) {
                ForEach(scamTips, id: \.self) { tip in
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "circle.fill")
                            .font(.system(size: 5))
                            .padding(.top, 7)

                        Text(lang.t(tip))
                            .font(.system(size: 14, weight: .medium))
                            .lineSpacing(3)
                            .multilineTextAlignment(.leading)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            .foregroundStyle(Theme.onSurface)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.goldFill, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(Theme.gold.opacity(0.5), lineWidth: 1)
        )
    }

    // MARK: - FAQ

    var faqCard: some View {
        VStack(spacing: 0) {
            cardHeader(
                symbol: "questionmark.circle",
                title: lang.t("Common questions"),
                subtitle: lang.t("Tap a question to see the answer")
            )

            ForEach(allFAQs) { item in
                RowDivider()

                AccordionRow(
                    title: lang.t(item.question),
                    isOpen: openFAQ == item.id,
                    onTap: {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                            openFAQ = (openFAQ == item.id) ? nil : item.id
                        }
                    }
                ) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(lang.t(item.answer))
                            .font(.system(size: 14, weight: .regular))
                            .foregroundStyle(Theme.onSurfaceVariant)
                            .lineSpacing(4)
                            .multilineTextAlignment(.leading)

                        ReadAloudButton(
                            id: "faq-\(item.id)",
                            title: lang.t(item.question),
                            textToSpeak: lang.t(item.question) + ". " + lang.t(item.answer),
                            style: .pill
                        )
                    }
                }
            }
        }
        .themeCard(border: 0.15, shadow: 0.08)
    }

    // MARK: - Places to get help

    var placesCard: some View {
        VStack(spacing: 0) {
            cardHeader(
                symbol: "mappin.and.ellipse",
                title: lang.t("Get help in person"),
                subtitle: lang.t("Places that can help you apply"),
                readAloudID: "help-places",
                readAloudText: lang.t("Get help in person") + ". " + helpPlaces.map { lang.t($0.title) + ": " + lang.t($0.detail) }.joined(separator: ". ")
            )

            ForEach(helpPlaces) { place in
                RowDivider()

                HStack(alignment: .top, spacing: 12) {
                    IconTile(symbol: place.symbol, size: 40, iconSize: 20)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(lang.t(place.title))
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(Theme.ink)

                        Text(lang.t(place.detail))
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(Theme.muted)
                            .lineSpacing(2)
                            .multilineTextAlignment(.leading)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(14)
            }
        }
        .themeCard(border: 0.15, shadow: 0.08)
    }

    // MARK: - Document guide

    var documentsCard: some View {
        VStack(spacing: 0) {
            cardHeader(
                symbol: "doc.text",
                title: lang.t("How to get your documents"),
                subtitle: lang.t("Tap a document to see where to get it")
            )

            ForEach(docGuides) { guide in
                RowDivider()

                AccordionRow(
                    symbol: guide.symbol,
                    title: lang.t(guide.name),
                    isOpen: openDoc == guide.id,
                    onTap: {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                            openDoc = (openDoc == guide.id) ? nil : guide.id
                        }
                    }
                ) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(lang.t("Where to get it"))
                            .font(.system(size: 11, weight: .bold))
                            .tracking(0.5)
                            .foregroundStyle(Theme.muted)

                        Text(lang.t(guide.whereToGet))
                            .font(.system(size: 14, weight: .regular))
                            .foregroundStyle(Theme.onSurfaceVariant)
                            .lineSpacing(4)
                            .multilineTextAlignment(.leading)

                        (
                            Text(lang.t("Tip:"))
                                .fontWeight(.semibold)
                                .foregroundStyle(Theme.primary)
                            +
                            Text(" " + lang.t(guide.tip))
                                .foregroundStyle(Theme.onSurface)
                        )
                        .font(.system(size: 13, weight: .medium))
                        .lineSpacing(2)
                        .multilineTextAlignment(.leading)
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Theme.surfaceLow, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                        ReadAloudButton(
                            id: "doc-guide-\(guide.id)",
                            title: lang.t(guide.name),
                            textToSpeak: [
                                lang.t(guide.name),
                                lang.t("Where to get it") + ": " + lang.t(guide.whereToGet),
                                lang.t("Tip:") + " " + lang.t(guide.tip)
                            ].joined(separator: ". "),
                            style: .pill
                        )
                    }
                }
            }
        }
        .themeCard(border: 0.15, shadow: 0.08)
    }

    // MARK: - Glossary

    var glossaryCard: some View {
        VStack(spacing: 0) {
            cardHeader(
                symbol: "character.book.closed",
                title: lang.t("Glossary"),
                subtitle: lang.t("Simple meanings of common words"),
                readAloudID: "help-glossary",
                readAloudText: lang.t("Glossary") + ". " + glossaryItems.map { lang.t($0.term) + ": " + lang.t($0.meaning) }.joined(separator: ". ")
            )

            ForEach(glossaryItems) { item in
                RowDivider()

                VStack(alignment: .leading, spacing: 4) {
                    Text(lang.t(item.term))
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Theme.primaryContainer)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 3)
                        .background(Theme.blush, in: Capsule())

                    Text(lang.t(item.meaning))
                        .font(.system(size: 14, weight: .regular))
                        .foregroundStyle(Theme.onSurfaceVariant)
                        .lineSpacing(3)
                        .multilineTextAlignment(.leading)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(14)
            }
        }
        .themeCard(border: 0.15, shadow: 0.08)
    }

    // MARK: - Call to action

    var findSchemesCard: some View {
        VStack(spacing: 12) {
            Text(lang.t("Not sure which schemes suit you?"))
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)

            PrimaryButton(title: lang.t("Find schemes for me")) {
                onFindSchemes()
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .themeCard(border: 0.15, shadow: 0.08)
    }

    // MARK: - Small helper

    func cardHeader(
        symbol: String,
        title: String,
        subtitle: String,
        readAloudID: String? = nil,
        readAloudText: String? = nil
    ) -> some View {
        HStack(spacing: 12) {
            IconTile(symbol: symbol, size: 40, iconSize: 20)

            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Theme.onSurface)

                Text(subtitle)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Theme.onSurfaceVariant)
            }

            Spacer(minLength: 8)

            if let readAloudID, let readAloudText {
                ReadAloudButton(
                    id: readAloudID,
                    title: title,
                    textToSpeak: readAloudText,
                    style: .iconOnly
                )
            }
        }
        .padding(16)
    }
}

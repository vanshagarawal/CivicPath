import Foundation

// One scheme = one Scheme value. To add a new scheme:
// 1. Add it to the allSchemes list below.
// 2. Add its matching rule inside findMatches() in ContentView.swift.

struct Scheme: Identifiable {
    let id: String          // short unique name, used to match rules to schemes
    let emoji: String
    let name: String
    let category: String
    let about: String
    let benefits: [String]
    let documents: [String]
    let website: String

    // Optional highlight row on the detail screen
    var highlightLabel: String? = nil
    var highlightValue: String? = nil
    var highlightBadge: String? = nil
}

// Details are general summaries. Always confirm the latest rules on the official website.
let allSchemes: [Scheme] = [
    Scheme(
        id: "pmjay",
        emoji: "🏥",
        name: "Ayushman Bharat - PM-JAY",
        category: "Health",
        about: "Health cover for eligible families.",
        benefits: [
            "Cashless treatment at listed hospitals",
            "Cover of up to ₹5 lakh per family per year",
            "Covers many hospital treatments and surgeries"
        ],
        documents: ["Aadhaar card", "Ration card", "Mobile number", "Family details"],
        website: "https://pmjay.gov.in",
        highlightLabel: "Annual Coverage",
        highlightValue: "₹5,00,000",
        highlightBadge: "Cashless"
    ),
    Scheme(
        id: "pmay",
        emoji: "🏠",
        name: "Pradhan Mantri Awas Yojana",
        category: "Housing",
        about: "Housing support for eligible households.",
        benefits: [
            "Financial help to build or buy a home",
            "Separate programmes for rural and urban areas"
        ],
        documents: ["Aadhaar card", "Income proof", "Bank account details", "Land or address proof"],
        website: "https://pmaymis.gov.in"
    ),
    Scheme(
        id: "ujjwala",
        emoji: "🔥",
        name: "Pradhan Mantri Ujjwala Yojana",
        category: "Energy",
        about: "Support for LPG connections for eligible households.",
        benefits: [
            "LPG connection in the name of a woman of the household",
            "Helps move from firewood to clean cooking fuel"
        ],
        documents: ["Aadhaar card", "Ration card", "Bank account details", "Passport-size photo"],
        website: "https://www.pmuy.gov.in"
    ),
    Scheme(
        id: "jandhan",
        emoji: "🏦",
        name: "Pradhan Mantri Jan Dhan Yojana",
        category: "Banking",
        about: "A scheme that helps people access a bank account.",
        benefits: [
            "Basic bank account with no minimum balance",
            "RuPay debit card",
            "Accident insurance cover linked to the card"
        ],
        documents: ["Aadhaar card", "Any valid ID proof", "Passport-size photo"],
        website: "https://pmjdy.gov.in",
        highlightLabel: "Minimum balance",
        highlightValue: "₹0",
        highlightBadge: "RuPay card"
    ),
    Scheme(
        id: "suryaghar",
        emoji: "☀️",
        name: "PM Surya Ghar: Muft Bijli Yojana",
        category: "Energy",
        about: "Support for eligible households installing rooftop solar.",
        benefits: [
            "Subsidy for installing rooftop solar",
            "Can reduce your monthly electricity bill"
        ],
        documents: ["Recent electricity bill", "Aadhaar card", "Bank account details", "Proof of rooftop ownership"],
        website: "https://pmsuryaghar.gov.in"
    ),
    Scheme(
        id: "nmms",
        emoji: "🎓",
        name: "National Means-cum-Merit Scholarship",
        category: "Education",
        about: "Scholarship support for eligible students.",
        benefits: [
            "Yearly scholarship for school students from lower-income families",
            "Helps students continue studying after class 8"
        ],
        documents: ["Aadhaar card", "Income certificate", "School marksheet", "Bank account details"],
        website: "https://scholarships.gov.in"
    ),
    Scheme(
        id: "kisan",
        emoji: "🌾",
        name: "PM-KISAN",
        category: "Farming",
        about: "Income support for eligible farmer families.",
        benefits: [
            "₹6,000 per year in three instalments",
            "Money is sent directly to your bank account"
        ],
        documents: ["Aadhaar card", "Land records", "Bank account details", "Mobile number"],
        website: "https://pmkisan.gov.in",
        highlightLabel: "Yearly Support",
        highlightValue: "₹6,000",
        highlightBadge: "Direct to bank"
    ),
    Scheme(
        id: "sukanya",
        emoji: "👧",
        name: "Sukanya Samriddhi Yojana",
        category: "Savings",
        about: "A savings scheme for an eligible girl child.",
        benefits: [
            "Government-backed savings account for a girl child",
            "Interest rate set by the government",
            "Tax benefits on deposits"
        ],
        documents: ["Girl child's birth certificate", "Parent or guardian ID proof", "Address proof"],
        website: "https://www.indiapost.gov.in"
    ),
    Scheme(
        id: "widow",
        emoji: "🕊️",
        name: "Widow Pension",
        category: "Pension",
        about: "Pension support for eligible widows.",
        benefits: [
            "Monthly pension support",
            "Amount can differ by state"
        ],
        documents: ["Aadhaar card", "Husband's death certificate", "Age proof", "Income or BPL proof", "Bank account details"],
        website: "https://nsap.nic.in"
    ),
    Scheme(
        id: "disability",
        emoji: "♿",
        name: "Disability Pension",
        category: "Pension",
        about: "Pension support for eligible people with disabilities.",
        benefits: [
            "Monthly pension support",
            "Amount can differ by state"
        ],
        documents: ["Aadhaar card", "Disability certificate", "Income or BPL proof", "Bank account details"],
        website: "https://nsap.nic.in"
    ),
    Scheme(
        id: "mudra",
        emoji: "🛠️",
        name: "PM Mudra Yojana",
        category: "Business",
        about: "Loans for small and self-employed businesses.",
        benefits: [
            "Collateral-free loans for small businesses",
            "Different loan sizes for new and growing businesses"
        ],
        documents: ["Aadhaar card", "PAN card", "Business proof or plan", "Bank statements"],
        website: "https://www.mudra.org.in"
    ),
    Scheme(
        id: "apy",
        emoji: "🧓",
        name: "Atal Pension Yojana",
        category: "Pension",
        about: "A pension plan to save for life after 60.",
        benefits: [
            "Fixed monthly pension after age 60",
            "Pension amount depends on how much you save each month"
        ],
        documents: ["Aadhaar card", "Bank account details", "Mobile number"],
        website: "https://www.jansuraksha.gov.in",
        highlightLabel: "Pension after 60",
        highlightValue: "₹1,000 – ₹5,000",
        highlightBadge: "Per month"
    )
]

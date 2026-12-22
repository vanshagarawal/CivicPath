import Foundation

// Extra words people might type when searching, in English, Hindi and Gujarati.
// Search also looks at each scheme's name, about, category, benefits and
// documents in all three languages, so these only add everyday words.
// Keys are scheme ids from Schemes.swift.

let schemeKeywords: [String: [String]] = [
    "pmjay": [
        "health insurance hospital treatment medical surgery cashless ayushman card",
        "स्वास्थ्य बीमा अस्पताल इलाज दवा आयुष्मान",
        "આરોગ્ય વીમો હોસ્પિટલ સારવાર આયુષ્માન"
    ],
    "pmay": [
        "house home housing awas build construct",
        "घर मकान आवास",
        "ઘર મકાન આવાસ"
    ],
    "ujjwala": [
        "gas lpg cylinder cooking stove",
        "गैस सिलेंडर चूल्हा रसोई",
        "ગેસ સિલિન્ડર ચૂલો રસોઈ"
    ],
    "jandhan": [
        "bank account zero balance savings debit card rupay",
        "बैंक खाता जीरो बैलेंस",
        "બેંક ખાતું ઝીરો બેલેન્સ"
    ],
    "suryaghar": [
        "solar electricity power bill rooftop panel free light",
        "सोलर बिजली बिल मुफ्त पैनल",
        "સોલાર વીજળી બિલ મફત પેનલ"
    ],
    "nmms": [
        "scholarship student school study education class 8 merit",
        "छात्रवृत्ति विद्यार्थी पढ़ाई स्कूल",
        "શિષ્યવૃત્તિ વિદ્યાર્થી અભ્યાસ શાળા"
    ],
    "kisan": [
        "farmer farming kisan agriculture land income support",
        "किसान खेती ज़मीन",
        "ખેડૂત ખેતી જમીન"
    ],
    "sukanya": [
        "girl daughter child savings education marriage",
        "बेटी बालिका बचत",
        "દીકરી બચત"
    ],
    "widow": [
        "widow pension old age monthly",
        "विधवा पेंशन",
        "વિધવા પેન્શન"
    ],
    "disability": [
        "disabled disability handicap divyang pension",
        "दिव्यांग विकलांग पेंशन",
        "દિવ્યાંગ પેન્શન"
    ],
    "mudra": [
        "loan business shop self employed startup",
        "ऋण लोन व्यवसाय दुकान",
        "લોન વ્યવસાય દુકાન"
    ],
    "apy": [
        "pension retirement old age saving 60",
        "पेंशन बुढ़ापा रिटायरमेंट",
        "પેન્શન ઘડપણ નિવૃત્તિ"
    ]
]

// Added to the main translation table in Translations.swift.

let searchRows: [TranslationRow] = [
    ("SCHEMES", "योजनाएं", "યોજનાઓ"),
    ("Browse all schemes", "सभी योजनाएं देखें", "બધી યોજનાઓ જુઓ"),
    ("Search by name or by what you need, like pension, loan or house.", "नाम से या अपनी ज़रूरत से खोजें, जैसे पेंशन, लोन या घर।", "નામથી અથવા તમારી જરૂરિયાતથી શોધો, જેમ કે પેન્શન, લોન કે ઘર."),
    ("Search schemes, e.g. pension, loan, house", "योजना खोजें, जैसे पेंशन, लोन, घर", "યોજના શોધો, જેમ કે પેન્શન, લોન, ઘર"),
    ("All", "सभी", "બધા"),
    ("scheme", "योजना", "યોજના"),
    ("schemes", "योजनाएं", "યોજનાઓ"),
    ("Matches you", "आपके लिए उपयुक्त", "તમને અનુકૂળ"),
    ("No schemes found", "कोई योजना नहीं मिली", "કોઈ યોજના મળી નથી"),
    ("Try a different word, like pension, loan or house, or pick another category.", "कोई दूसरा शब्द आज़माएँ, जैसे पेंशन, लोन या घर, या कोई दूसरी श्रेणी चुनें।", "કોઈ બીજો શબ્દ અજમાવો, જેમ કે પેન્શન, લોન કે ઘર, અથવા બીજી શ્રેણી પસંદ કરો."),
    ("Clear search", "खोज साफ़ करें", "શોધ સાફ કરો")
]

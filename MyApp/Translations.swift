import SwiftUI

// MARK: - Languages

enum AppLanguage: String, CaseIterable, Identifiable {
    case english = "en"
    case hindi = "hi"
    case gujarati = "gu"

    var id: String { rawValue }

    // Name shown on the language picker (always in its own script)
    var label: String {
        switch self {
        case .english:
            return "English"
        case .hindi:
            return "हिन्दी"
        case .gujarati:
            return "ગુજરાતી"
        }
    }

    /// Give it the English text, get back the text in this language.
    /// If a translation is missing, the English text is shown instead.
    func t(_ text: String) -> String {
        if self == .english {
            return text
        }
        guard let row = translations[text] else {
            return text
        }
        if self == .hindi {
            return row.hi
        }
        return row.gu
    }
}

// MARK: - Makes the chosen language available to every view

struct AppLanguageKey: EnvironmentKey {
    static let defaultValue: AppLanguage = .english
}

extension EnvironmentValues {
    var appLanguage: AppLanguage {
        get { self[AppLanguageKey.self] }
        set { self[AppLanguageKey.self] = newValue }
    }
}

// MARK: - Translation table
// To translate a new sentence: add a row here as (English, Hindi, Gujarati).
// The English text must match EXACTLY what you pass to t().

typealias TranslationRow = (en: String, hi: String, gu: String)

let translations: [String: (hi: String, gu: String)] = {
    var result: [String: (hi: String, gu: String)] = [:]
    let allRows: [TranslationRow] = uiRows + optionRows + reasonRows + schemeRows + benefitRows + documentRows + helpRows + searchRows + savedRows + voiceRows + docScanRows
    for row in allRows {
        if result[row.en] == nil {
            result[row.en] = (hi: row.hi, gu: row.gu)
        }
    }
    return result
}()

// Screen text

let uiRows: [TranslationRow] = [
    ("PERSONALISE YOUR SEARCH", "अपनी खोज को अपने अनुसार बनाएं", "તમારી શોધ તમારા મુજબ બનાવો"),
    ("Find schemes to explore", "देखने के लिए योजनाएं खोजें", "જોવા માટે યોજનાઓ શોધો"),
    ("Tell us a little about your household.", "अपने परिवार के बारे में थोड़ा बताएं।", "તમારા પરિવાર વિશે થોડું જણાવો."),
    ("Age", "आयु", "ઉંમર"),
    ("Gender", "लिंग", "લિંગ"),
    ("Primary occupation", "मुख्य व्यवसाय", "મુખ્ય વ્યવસાય"),
    ("Annual family income", "परिवार की वार्षिक आय", "પરિવારની વાર્ષિક આવક"),
    ("Combined income of earning family members.", "कमाने वाले परिवार के सदस्यों की कुल आय।", "કમાતા પરિવારના સભ્યોની કુલ આવક."),
    ("A few more details", "कुछ और जानकारी", "થોડી વધુ માહિતી"),
    ("Slide each switch to YES or NO.", "हर स्विच को हाँ या नहीं पर स्लाइड करें।", "દરેક સ્વિચને હા અથવા ના પર સ્લાઇડ કરો."),
    ("YES", "हाँ", "હા"),
    ("NO", "नहीं", "ના"),
    ("I own agricultural land", "मेरे पास खेती की ज़मीन है", "મારી પાસે ખેતીની જમીન છે"),
    ("I have a bank account", "मेरा बैंक खाता है", "મારું બેંક ખાતું છે"),
    ("I live with a disability", "मुझमें दिव्यांगता है", "મને દિવ્યાંગતા છે"),
    ("I am a widow", "मैं विधवा हूँ", "હું વિધવા છું"),
    ("I have a daughter under 10", "मेरी 10 साल से कम उम्र की बेटी है", "મારી 10 વર્ષથી નાની દીકરી છે"),
    ("Show my potential matches", "मेरी संभावित योजनाएं दिखाएं", "મારી સંભવિત યોજનાઓ બતાવો"),
    ("Your answers are not saved.", "आपके जवाब सेव नहीं किए जाते।", "તમારા જવાબો સાચવવામાં આવતા નથી."),
    ("A PLACE TO START", "शुरुआत के लिए", "શરૂઆત માટે"),
    ("Your potential matches", "आपकी संभावित योजनाएं", "તમારી સંભવિત યોજનાઓ"),
    ("These are suggestions based on your answers. Check each scheme's official rules to confirm eligibility.", "ये आपके जवाबों पर आधारित सुझाव हैं। पात्रता की पुष्टि के लिए हर योजना के आधिकारिक नियम देखें।", "આ તમારા જવાબો પર આધારિત સૂચનો છે. પાત્રતા ચકાસવા માટે દરેક યોજનાના સત્તાવાર નિયમો જુઓ."),
    ("schemes matched", "योजनाएं मिलीं", "યોજનાઓ મળી"),
    ("No potential matches were found. You can go back and update your answers.", "कोई संभावित योजना नहीं मिली। आप वापस जाकर अपने जवाब बदल सकते हैं।", "કોઈ સંભવિત યોજના મળી નથી. તમે પાછા જઈને તમારા જવાબો બદલી શકો છો."),
    ("Tap a scheme to see benefits and documents.", "लाभ और दस्तावेज़ देखने के लिए योजना पर टैप करें।", "લાભ અને દસ્તાવેજો જોવા માટે યોજના પર ટેપ કરો."),
    ("Start a new search", "नई खोज शुरू करें", "નવી શોધ શરૂ કરો"),
    ("Worth checking", "देखने लायक", "જોવા જેવી"),
    ("Why this showed up", "यह क्यों दिखा", "આ કેમ દેખાયું"),
    ("Benefits", "लाभ", "લાભ"),
    ("Documents checklist", "दस्तावेज़ चेकलिस्ट", "દસ્તાવેજ ચેકલિસ્ટ"),
    ("ready", "तैयार", "તૈયાર"),
    ("Typical documents. Rules can change, so confirm everything on the official website.", "सामान्य दस्तावेज़। नियम बदल सकते हैं, इसलिए सब कुछ आधिकारिक वेबसाइट पर जाँच लें।", "સામાન્ય દસ્તાવેજો. નિયમો બદલાઈ શકે છે, તેથી બધું સત્તાવાર વેબસાઇટ પર ચકાસી લો."),
    ("Open official website", "आधिकारिक वेबसाइट खोलें", "સત્તાવાર વેબસાઇટ ખોલો"),
    ("Close", "बंद करें", "બંધ કરો"),
    ("Scheme Finder", "योजना खोजक", "યોજના શોધક"),
    ("Find government schemes made for you", "आपके लिए बनी सरकारी योजनाएं खोजें", "તમારા માટે બનેલી સરકારી યોજનાઓ શોધો"),
    ("Official Welfare Portal", "आधिकारिक कल्याण पोर्टल", "સત્તાવાર કલ્યાણ પોર્ટલ"),
    ("Empowering Indian Citizens", "भारतीय नागरिकों को सशक्त बनाना", "ભારતીય નાગરિકોને સશક્ત બનાવવા"),
    ("Transparent Public Governance", "पारदर्शी सार्वजनिक शासन", "પારદર્શક જાહેર શાસન"),
    ("Completed years", "पूरे हुए वर्ष", "પૂર્ણ થયેલ વર્ષ"),
    ("Schemes", "योजनाएं", "યોજનાઓ"),
    ("Eligibility", "पात्रता", "પાત્રતા"),
    ("Saved", "सहेजे गए", "સાચવેલ"),
    ("Help Desk", "सहायता केंद्र", "સહાય કેન્દ્ર"),
    ("Coming soon", "जल्द आ रहा है", "ટૂંક સમયમાં આવી રહ્યું છે"),
    ("Lang", "भाषा", "ભાષા"),
    ("Auto Evaluated", "स्वतः मूल्यांकित", "આપમેળે મૂલ્યાંકિત"),
    ("Select Language", "भाषा चुनें", "ભાષા પસંદ કરો"),
    ("No matches found", "कोई योजना नहीं मिली", "કોઈ યોજના મળી નથી"),
    ("No potential matches were found based on the filters provided. You can go back and update your household answers or broaden your search criteria.", "दिए गए विवरण के आधार पर कोई संभावित योजना नहीं मिली। आप वापस जाकर अपने परिवार के जवाब बदल सकते हैं या खोज का दायरा बढ़ा सकते हैं।", "આપેલી માહિતીના આધારે કોઈ સંભવિત યોજના મળી નથી. તમે પાછા જઈને તમારા પરિવારના જવાબો બદલી શકો છો અથવા શોધનો વ્યાપ વધારી શકો છો."),
    ("Tip:", "सुझाव:", "ટિપ:"),
    ("Check if your occupation or state criteria can be expanded, or visit your nearest Gram Panchayat / CSC Kendra.", "देखें कि आपके व्यवसाय या राज्य के मानदंड बढ़ाए जा सकते हैं या नहीं, या अपनी नज़दीकी ग्राम पंचायत / सीएससी केंद्र पर जाएँ।", "તમારા વ્યવસાય કે રાજ્યના માપદંડ વધારી શકાય કે નહીં તે તપાસો, અથવા તમારી નજીકની ગ્રામ પંચાયત / CSC કેન્દ્રની મુલાકાત લો."),
    ("Help Desk & FAQ", "सहायता केंद्र और FAQ", "સહાય કેન્દ્ર અને FAQ"),
    ("Scheme Detail", "योजना विवरण", "યોજનાની વિગતો"),
    ("Central Govt", "केंद्र सरकार", "કેન્દ્ર સરકાર"),
    ("Readiness check", "तैयारी जाँच", "તૈયારી ચકાસણી"),
    ("Back to schemes list", "योजनाओं की सूची पर वापस", "યોજનાઓની યાદી પર પાછા"),
    ("Annual Coverage", "वार्षिक कवरेज", "વાર્ષિક કવરેજ"),
    ("Cashless", "कैशलेस", "કેશલેસ"),
    ("Minimum balance", "न्यूनतम बैलेंस", "લઘુત્તમ બેલેન્સ"),
    ("RuPay card", "रुपे कार्ड", "રૂપે કાર્ડ"),
    ("Yearly Support", "वार्षिक सहायता", "વાર્ષિક સહાય"),
    ("Direct to bank", "सीधे बैंक में", "સીધા બેંકમાં"),
    ("Pension after 60", "60 के बाद पेंशन", "60 પછી પેન્શન"),
    ("Per month", "प्रति माह", "દર મહિને")
]

// Values of the form choices

let optionRows: [TranslationRow] = [
    ("Female", "महिला", "સ્ત્રી"),
    ("Male", "पुरुष", "પુરુષ"),
    ("Other", "अन्य", "અન્ય"),
    ("Farmer", "किसान", "ખેડૂત"),
    ("Student", "छात्र", "વિદ્યાર્થી"),
    ("Salaried", "वेतनभोगी", "પગારદાર"),
    ("Self-employed", "स्वरोजगार", "સ્વરોજગાર"),
    ("Unemployed", "बेरोजगार", "બેરોજગાર"),
    ("Below 3 lakh", "3 लाख से कम", "3 લાખથી ઓછી"),
    ("3 to 6 lakh", "3 से 6 लाख", "3 થી 6 લાખ"),
    ("6 to 10 lakh", "6 से 10 लाख", "6 થી 10 લાખ"),
    ("Above 10 lakh", "10 लाख से अधिक", "10 લાખથી વધુ")
]

// "Why it matched" sentences

let reasonRows: [TranslationRow] = [
    ("Your selected income range makes this worth checking.", "आपकी चुनी हुई आय सीमा के कारण इसे देखना उचित है।", "તમારી પસંદ કરેલી આવક શ્રેણીને કારણે આ તપાસવા જેવી છે."),
    ("You selected Female and a lower income range.", "आपने महिला और कम आय सीमा चुनी है।", "તમે સ્ત્રી અને ઓછી આવક શ્રેણી પસંદ કરી છે."),
    ("You indicated that you do not have a bank account.", "आपने बताया कि आपका बैंक खाता नहीं है।", "તમે જણાવ્યું કે તમારું બેંક ખાતું નથી."),
    ("You selected Student, age 18 or under, and the lowest income range.", "आपने छात्र, 18 वर्ष या उससे कम आयु और सबसे कम आय सीमा चुनी है।", "તમે વિદ્યાર્થી, 18 વર્ષ કે તેથી ઓછી ઉંમર અને સૌથી ઓછી આવક શ્રેણી પસંદ કરી છે."),
    ("You selected Farmer and indicated that you own agricultural land.", "आपने किसान चुना और बताया कि आपके पास खेती की ज़मीन है।", "તમે ખેડૂત પસંદ કર્યું અને જણાવ્યું કે તમારી પાસે ખેતીની જમીન છે."),
    ("You indicated that you have a daughter under 10.", "आपने बताया कि आपकी 10 साल से कम उम्र की बेटी है।", "તમે જણાવ્યું કે તમારી 10 વર્ષથી નાની દીકરી છે."),
    ("You selected Widow, age 40 or above, and a lower income range.", "आपने विधवा, 40 वर्ष या उससे अधिक आयु और कम आय सीमा चुनी है।", "તમે વિધવા, 40 વર્ષ કે તેથી વધુ ઉંમર અને ઓછી આવક શ્રેણી પસંદ કરી છે."),
    ("You indicated a disability and selected a lower income range.", "आपने दिव्यांगता बताई और कम आय सीमा चुनी है।", "તમે દિવ્યાંગતા જણાવી અને ઓછી આવક શ્રેણી પસંદ કરી છે."),
    ("You selected Self-employed.", "आपने स्वरोजगार चुना है।", "તમે સ્વરોજગાર પસંદ કર્યું છે."),
    ("You have a bank account and are between 18 and 40.", "आपका बैंक खाता है और आपकी आयु 18 से 40 वर्ष के बीच है।", "તમારું બેંક ખાતું છે અને તમારી ઉંમર 18 થી 40 વર્ષ વચ્ચે છે.")
]

// Scheme names, categories and one-line descriptions

let schemeRows: [TranslationRow] = [
    ("Health", "स्वास्थ्य", "આરોગ્ય"),
    ("Housing", "आवास", "આવાસ"),
    ("Energy", "ऊर्जा", "ઊર્જા"),
    ("Banking", "बैंकिंग", "બેંકિંગ"),
    ("Education", "शिक्षा", "શિક્ષણ"),
    ("Farming", "खेती", "ખેતી"),
    ("Savings", "बचत", "બચત"),
    ("Pension", "पेंशन", "પેન્શન"),
    ("Business", "व्यवसाय", "વ્યવસાય"),

    ("Ayushman Bharat - PM-JAY", "आयुष्मान भारत - PM-JAY", "આયુષ્માન ભારત - PM-JAY"),
    ("Pradhan Mantri Awas Yojana", "प्रधानमंत्री आवास योजना", "પ્રધાનમંત્રી આવાસ યોજના"),
    ("Pradhan Mantri Ujjwala Yojana", "प्रधानमंत्री उज्ज्वला योजना", "પ્રધાનમંત્રી ઉજ્જવલા યોજના"),
    ("Pradhan Mantri Jan Dhan Yojana", "प्रधानमंत्री जन धन योजना", "પ્રધાનમંત્રી જન ધન યોજના"),
    ("PM Surya Ghar: Muft Bijli Yojana", "पीएम सूर्य घर: मुफ्त बिजली योजना", "પીએમ સૂર્ય ઘર: મફત વીજળી યોજના"),
    ("National Means-cum-Merit Scholarship", "राष्ट्रीय साधन-सह-योग्यता छात्रवृत्ति", "રાષ્ટ્રીય સાધન-સહ-યોગ્યતા શિષ્યવૃત્તિ"),
    ("PM-KISAN", "पीएम-किसान", "પીએમ-કિસાન"),
    ("Sukanya Samriddhi Yojana", "सुकन्या समृद्धि योजना", "સુકન્યા સમૃદ્ધિ યોજના"),
    ("Widow Pension", "विधवा पेंशन", "વિધવા પેન્શન"),
    ("Disability Pension", "दिव्यांग पेंशन", "દિવ્યાંગ પેન્શન"),
    ("PM Mudra Yojana", "पीएम मुद्रा योजना", "પીએમ મુદ્રા યોજના"),
    ("Atal Pension Yojana", "अटल पेंशन योजना", "અટલ પેન્શન યોજના"),

    ("Health cover for eligible families.", "पात्र परिवारों के लिए स्वास्थ्य कवर।", "પાત્ર પરિવારો માટે આરોગ્ય કવચ."),
    ("Housing support for eligible households.", "पात्र परिवारों के लिए आवास सहायता।", "પાત્ર પરિવારો માટે આવાસ સહાય."),
    ("Support for LPG connections for eligible households.", "पात्र परिवारों के लिए एलपीजी कनेक्शन में सहायता।", "પાત્ર પરિવારો માટે એલપીજી કનેક્શનમાં સહાય."),
    ("A scheme that helps people access a bank account.", "बैंक खाता खोलने में मदद करने वाली योजना।", "બેંક ખાતું ખોલવામાં મદદ કરતી યોજના."),
    ("Support for eligible households installing rooftop solar.", "छत पर सोलर लगाने वाले पात्र परिवारों के लिए सहायता।", "છત પર સોલાર લગાવતા પાત્ર પરિવારો માટે સહાય."),
    ("Scholarship support for eligible students.", "पात्र छात्रों के लिए छात्रवृत्ति सहायता।", "પાત્ર વિદ્યાર્થીઓ માટે શિષ્યવૃત્તિ સહાય."),
    ("Income support for eligible farmer families.", "पात्र किसान परिवारों के लिए आय सहायता।", "પાત્ર ખેડૂત પરિવારો માટે આવક સહાય."),
    ("A savings scheme for an eligible girl child.", "पात्र बालिका के लिए बचत योजना।", "પાત્ર દીકરી માટે બચત યોજના."),
    ("Pension support for eligible widows.", "पात्र विधवाओं के लिए पेंशन सहायता।", "પાત્ર વિધવાઓ માટે પેન્શન સહાય."),
    ("Pension support for eligible people with disabilities.", "पात्र दिव्यांगजनों के लिए पेंशन सहायता।", "પાત્ર દિવ્યાંગજનો માટે પેન્શન સહાય."),
    ("Loans for small and self-employed businesses.", "छोटे और स्वरोजगार वाले व्यवसायों के लिए ऋण।", "નાના અને સ્વરોજગાર વ્યવસાયો માટે લોન."),
    ("A pension plan to save for life after 60.", "60 वर्ष के बाद के जीवन के लिए बचत वाली पेंशन योजना।", "60 વર્ષ પછીના જીવન માટે બચત કરતી પેન્શન યોજના.")
]

// Benefit lines

let benefitRows: [TranslationRow] = [
    ("Cashless treatment at listed hospitals", "सूचीबद्ध अस्पतालों में कैशलेस इलाज", "યાદીબદ્ધ હોસ્પિટલોમાં કેશલેસ સારવાર"),
    ("Cover of up to ₹5 lakh per family per year", "प्रति परिवार प्रति वर्ष ₹5 लाख तक का कवर", "દર પરિવાર દર વર્ષે ₹5 લાખ સુધીનું કવચ"),
    ("Covers many hospital treatments and surgeries", "कई अस्पताल इलाज और सर्जरी शामिल", "ઘણી હોસ્પિટલ સારવાર અને સર્જરીનો સમાવેશ"),
    ("Financial help to build or buy a home", "घर बनाने या खरीदने के लिए आर्थिक मदद", "ઘર બનાવવા કે ખરીદવા માટે આર્થિક મદદ"),
    ("Separate programmes for rural and urban areas", "ग्रामीण और शहरी क्षेत्रों के लिए अलग कार्यक्रम", "ગ્રામીણ અને શહેરી વિસ્તારો માટે અલગ કાર્યક્રમો"),
    ("LPG connection in the name of a woman of the household", "घर की महिला के नाम पर एलपीजी कनेक्शन", "ઘરની મહિલાના નામે એલપીજી કનેક્શન"),
    ("Helps move from firewood to clean cooking fuel", "लकड़ी से स्वच्छ खाना पकाने के ईंधन की ओर बढ़ने में मदद", "લાકડાંમાંથી સ્વચ્છ રસોઈ ઇંધણ તરફ જવામાં મદદ"),
    ("Basic bank account with no minimum balance", "बिना न्यूनतम बैलेंस वाला बुनियादी बैंक खाता", "લઘુત્તમ બેલેન્સ વગરનું મૂળભૂત બેંક ખાતું"),
    ("RuPay debit card", "रुपे डेबिट कार्ड", "રૂપે ડેબિટ કાર્ડ"),
    ("Accident insurance cover linked to the card", "कार्ड से जुड़ा दुर्घटना बीमा कवर", "કાર્ડ સાથે જોડાયેલ અકસ્માત વીમા કવચ"),
    ("Subsidy for installing rooftop solar", "छत पर सोलर लगाने के लिए सब्सिडी", "છત પર સોલાર લગાવવા માટે સબસિડી"),
    ("Can reduce your monthly electricity bill", "आपका मासिक बिजली बिल कम हो सकता है", "તમારું માસિક વીજ બિલ ઘટી શકે છે"),
    ("Yearly scholarship for school students from lower-income families", "कम आय वाले परिवारों के स्कूली छात्रों के लिए वार्षिक छात्रवृत्ति", "ઓછી આવક ધરાવતા પરિવારોના શાળાના વિદ્યાર્થીઓ માટે વાર્ષિક શિષ્યવૃત્તિ"),
    ("Helps students continue studying after class 8", "कक्षा 8 के बाद पढ़ाई जारी रखने में मदद", "ધોરણ 8 પછી અભ્યાસ ચાલુ રાખવામાં મદદ"),
    ("₹6,000 per year in three instalments", "प्रति वर्ष ₹6,000, तीन किस्तों में", "દર વર્ષે ₹6,000, ત્રણ હપ્તામાં"),
    ("Money is sent directly to your bank account", "पैसा सीधे आपके बैंक खाते में भेजा जाता है", "પૈસા સીધા તમારા બેંક ખાતામાં મોકલાય છે"),
    ("Government-backed savings account for a girl child", "बालिका के लिए सरकार समर्थित बचत खाता", "દીકરી માટે સરકાર સમર્થિત બચત ખાતું"),
    ("Interest rate set by the government", "ब्याज दर सरकार तय करती है", "વ્યાજ દર સરકાર નક્કી કરે છે"),
    ("Tax benefits on deposits", "जमा पर कर लाभ", "જમા પર કર લાભ"),
    ("Monthly pension support", "मासिक पेंशन सहायता", "માસિક પેન્શન સહાય"),
    ("Amount can differ by state", "राशि राज्य के अनुसार अलग हो सकती है", "રકમ રાજ્ય પ્રમાણે અલગ હોઈ શકે છે"),
    ("Collateral-free loans for small businesses", "छोटे व्यवसायों के लिए बिना गारंटी ऋण", "નાના વ્યવસાયો માટે ગેરંટી વગરની લોન"),
    ("Different loan sizes for new and growing businesses", "नए और बढ़ते व्यवसायों के लिए अलग-अलग ऋण राशि", "નવા અને વિકસતા વ્યવસાયો માટે અલગ-અલગ લોન રકમ"),
    ("Fixed monthly pension after age 60", "60 वर्ष के बाद निश्चित मासिक पेंशन", "60 વર્ષ પછી નિશ્ચિત માસિક પેન્શન"),
    ("Pension amount depends on how much you save each month", "पेंशन राशि इस पर निर्भर करती है कि आप हर महीने कितनी बचत करते हैं", "પેન્શનની રકમ તમે દર મહિને કેટલી બચત કરો છો તેના પર આધાર રાખે છે")
]

// Document names

let documentRows: [TranslationRow] = [
    ("Aadhaar card", "आधार कार्ड", "આધાર કાર્ડ"),
    ("Ration card", "राशन कार्ड", "રેશન કાર્ડ"),
    ("Mobile number", "मोबाइल नंबर", "મોબાઇલ નંબર"),
    ("Family details", "परिवार का विवरण", "પરિવારની વિગતો"),
    ("Income proof", "आय प्रमाण", "આવકનો પુરાવો"),
    ("Bank account details", "बैंक खाते का विवरण", "બેંક ખાતાની વિગતો"),
    ("Land or address proof", "ज़मीन या पते का प्रमाण", "જમીન અથવા સરનામાનો પુરાવો"),
    ("Passport-size photo", "पासपोर्ट साइज़ फोटो", "પાસપોર્ટ સાઇઝ ફોટો"),
    ("Any valid ID proof", "कोई भी मान्य पहचान पत्र", "કોઈપણ માન્ય ઓળખ પુરાવો"),
    ("Recent electricity bill", "हालिया बिजली बिल", "તાજેતરનું વીજ બિલ"),
    ("Proof of rooftop ownership", "छत के स्वामित्व का प्रमाण", "છતની માલિકીનો પુરાવો"),
    ("Income certificate", "आय प्रमाण पत्र", "આવકનું પ્રમાણપત્ર"),
    ("School marksheet", "स्कूल की मार्कशीट", "શાળાની માર્કશીટ"),
    ("Land records", "ज़मीन के रिकॉर्ड", "જમીનના રેકોર્ડ"),
    ("Girl child's birth certificate", "बालिका का जन्म प्रमाण पत्र", "દીકરીનું જન્મ પ્રમાણપત્ર"),
    ("Parent or guardian ID proof", "माता-पिता या अभिभावक का पहचान पत्र", "માતા-પિતા કે વાલીનો ઓળખ પુરાવો"),
    ("Address proof", "पते का प्रमाण", "સરનામાનો પુરાવો"),
    ("Husband's death certificate", "पति का मृत्यु प्रमाण पत्र", "પતિનું મૃત્યુ પ્રમાણપત્ર"),
    ("Age proof", "आयु प्रमाण", "ઉંમરનો પુરાવો"),
    ("Income or BPL proof", "आय या बीपीएल प्रमाण", "આવક અથવા બીપીએલ પુરાવો"),
    ("Disability certificate", "दिव्यांगता प्रमाण पत्र", "દિવ્યાંગતા પ્રમાણપત્ર"),
    ("PAN card", "पैन कार्ड", "પાન કાર્ડ"),
    ("Business proof or plan", "व्यवसाय का प्रमाण या योजना", "વ્યવસાયનો પુરાવો અથવા યોજના"),
    ("Bank statements", "बैंक स्टेटमेंट", "બેંક સ્ટેટમેન્ટ")
]

// Voice input & read-aloud

let voiceRows: [TranslationRow] = [
    ("Listen", "सुनें", "સાંભળો"),
    ("Stop", "रोकें", "રોકો"),
    ("Read aloud", "ज़ोर से पढ़ें", "મોટેથી વાંચો"),
    ("Stop reading", "पढ़ना रोकें", "વાંચવાનું રોકો"),
    ("Reading aloud", "ज़ोर से पढ़ा जा रहा है", "મોટેથી વંચાઈ રહ્યું છે"),
    ("Slow", "धीमा", "ધીમું"),
    ("Normal", "सामान्य", "સામાન્ય"),
    ("VOICE ASSISTANT", "वॉइस असिस्टेंट", "વૉઇસ સહાયક"),
    ("AI", "AI", "AI"),
    ("Fill form by voice", "आवाज़ से फ़ॉर्म भरें", "અવાજથી ફોર્મ ભરો"),
    ("Speak about yourself and we will fill the answers for you.", "अपने बारे में बोलें और हम आपके लिए जवाब भर देंगे।", "તમારા વિશે બોલો અને અમે તમારા માટે જવાબો ભરી દઈશું."),
    ("Voice example", "आवाज़ का उदाहरण", "અવાજનું ઉદાહરણ"),
    ("Say something like: I am a 45 year old female farmer, income below 3 lakh, I own land and have a bank account.", "कुछ इस तरह कहें: मैं 45 साल की महिला किसान हूँ, आय 3 लाख से कम है, मेरे पास ज़मीन और बैंक खाता है।", "આવું કંઈક કહો: હું 45 વર્ષની મહિલા ખેડૂત છું, આવક 3 લાખથી ઓછી છે, મારી પાસે જમીન અને બેંક ખાતું છે."),
    ("Tap to speak your details", "बोलकर जानकारी देने के लिए टैप करें", "બોલીને વિગતો આપવા ટેપ કરો"),
    ("Listening... Tap when done", "सुन रहा है... पूरा होने पर टैप करें", "સાંભળી રહ્યું છે... પૂર્ણ થાય ત્યારે ટેપ કરો"),
    ("Speak now...", "अब बोलें...", "હવે બોલો..."),
    ("Example: \"I am a 45 year old female farmer, income below 3 lakh, I own land.\"", "उदाहरण: \"मैं 45 साल की महिला किसान हूँ, आय 3 लाख से कम है, मेरे पास ज़मीन है।\"", "ઉદાહરણ: \"હું 45 વર્ષની મહિલા ખેડૂત છું, આવક 3 લાખથી ઓછી છે, મારી પાસે જમીન છે.\""),
    ("Updated from your voice:", "आपकी आवाज़ से अपडेट किया गया:", "તમારા અવાજથી અપડેટ કર્યું:"),
    ("Read summary", "सारांश सुनें", "સારાંશ સાંભળો"),
    ("Your answers", "आपके जवाब", "તમારા જવાબો"),
    ("Read my answers aloud", "मेरे जवाब ज़ोर से सुनें", "મારા જવાબો મોટેથી સાંભળો"),
    ("You can tap the microphone to speak your age, gender, occupation, income, and household details, or adjust each card below.", "आप अपनी आयु, लिंग, व्यवसाय, आय और परिवार की जानकारी बोलने के लिए माइक्रोफ़ोन पर टैप कर सकते हैं, या नीचे हर कार्ड को बदल सकते हैं।", "તમે તમારી ઉંમર, લિંગ, વ્યવસાય, આવક અને પરિવારની વિગતો બોલવા માટે માઇક્રોફોન પર ટેપ કરી શકો છો, અથવા નીચેના દરેક કાર્ડમાં ફેરફાર કરી શકો છો."),
    ("Your current answers are", "आपके वर्तमान जवाब हैं", "તમારા હાલના જવાબો છે"),
    ("No form fields matched. Try saying your age, job, or income.", "कोई जानकारी मेल नहीं खाई। अपनी आयु, व्यवसाय या आय बोलकर देखें।", "કોઈ વિગત મેળ ખાતી નથી. તમારી ઉંમર, વ્યવસાય અથવા આવક બોલવાનો પ્રયાસ કરો."),
    ("Voice update", "आवाज़ से अपडेट", "અવાજથી અપડેટ"),
    ("Stop listening", "सुनना बंद करें", "સાંભળવાનું બંધ કરો"),
    ("Voice search", "आवाज़ से खोजें", "અવાજથી શોધો"),
    ("Listening... Speak what you need", "सुन रहा है... जो चाहिए वह बोलें", "સાંભળી રહ્યું છે... તમને શું જોઈએ છે તે બોલો"),
    ("Please allow Speech Recognition in Settings to use voice input.", "आवाज़ से लिखने के लिए कृपया सेटिंग्स में स्पीच रिकग्निशन की अनुमति दें।", "વૉઇસ ઇનપુટ વાપરવા માટે કૃપા કરીને સેટિંગ્સમાં સ્પીચ રેકગ્નિશનની મંજૂરી આપો."),
    ("Please allow Microphone access in Settings to use voice input.", "आवाज़ से लिखने के लिए कृपया सेटिंग्स में माइक्रोफ़ोन की अनुमति दें।", "વૉઇસ ઇનપુટ વાપરવા માટે કૃપા કરીને સેટિંગ્સમાં માઇક્રોફોનની મંજૂરી આપો."),
    ("Voice recognition is not available right now. Please try again.", "आवाज़ पहचान अभी उपलब्ध नहीं है। कृपया फिर से प्रयास करें।", "વૉઇસ ઓળખ અત્યારે ઉપલબ્ધ નથી. કૃપા કરીને ફરી પ્રયાસ કરો."),
    ("Could not start the microphone. Please try again.", "माइक्रोफ़ोन शुरू नहीं हो सका। कृपया फिर से प्रयास करें।", "માઇક્રોફોન શરૂ થઈ શક્યું નહીં. કૃપા કરીને ફરી પ્રયાસ કરો."),
    ("Could not hear clearly. Please tap the mic and try again.", "साफ़ सुनाई नहीं दिया। कृपया माइक पर टैप करके फिर से बोलें।", "સ્પષ્ટ સંભળાયું નહીં. કૃપા કરીને માઇક પર ટેપ કરીને ફરી પ્રયાસ કરો.")
]



extension AppLanguage {
    /// Locale identifier used for Speech-to-Text and Text-to-Speech.
    var speechLocaleID: String {
        switch self {
        case .english:
            return "en-IN"
        case .hindi:
            return "hi-IN"
        case .gujarati:
            return "gu-IN"
        }
    }

    /// Fallback locale identifiers if the primary locale voice/recognizer is unavailable.
    var fallbackSpeechLocaleIDs: [String] {
        switch self {
        case .english:
            return ["en-IN", "en-US", "en-GB"]
        case .hindi:
            return ["hi-IN", "en-IN"]
        case .gujarati:
            return ["gu-IN", "hi-IN", "en-IN"]
        }
    }
}


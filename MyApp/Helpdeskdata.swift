import Foundation

// All Help Desk content lives here, like Schemes.swift does for schemes.
// To add an FAQ, place, document or glossary word:
// 1. Add it to the matching list below.
// 2. Add a row for each new English sentence to helpRows at the bottom
//    (English, Hindi, Gujarati). The English must match EXACTLY.

struct FAQItem: Identifiable {
    let id: String
    let question: String
    let answer: String
}

struct HelpPlace: Identifiable {
    var id: String { title }
    let symbol: String
    let title: String
    let detail: String
}

struct DocGuide: Identifiable {
    var id: String { name }
    let name: String        // reuses the document names from Schemes.swift
    let symbol: String
    let whereToGet: String
    let tip: String
}

struct GlossaryItem: Identifiable {
    var id: String { term }
    let term: String
    let meaning: String
}

// MARK: - Scam safety tips

let scamTips: [String] = [
    "Never share your OTP, PIN or password with anyone.",
    "No one can guarantee approval of a scheme for a fee.",
    "Check that a website is official before entering personal details. Most government sites end in .gov.in or .nic.in."
]

// MARK: - FAQ

let allFAQs: [FAQItem] = [
    FAQItem(
        id: "data",
        question: "Is my data saved?",
        answer: "No. Your answers are only used to find matches and are not saved."
    ),
    FAQItem(
        id: "worth",
        question: "Does 'Worth checking' mean I am eligible?",
        answer: "No. It means the scheme may suit you based on your answers. The final decision is made by the scheme's authorities, so check the official rules."
    ),
    FAQItem(
        id: "nomatch",
        question: "Why did I get no matches, or fewer than I expected?",
        answer: "Matches depend on the answers you gave. Try changing your age, occupation or income range, or ask at your nearest Gram Panchayat / CSC Kendra."
    ),
    FAQItem(
        id: "apply",
        question: "How do I apply for a scheme?",
        answer: "Open the scheme, check the documents checklist, then apply on the official website or visit your nearest CSC Kendra or government office."
    ),
    FAQItem(
        id: "pay",
        question: "Do I have to pay to apply?",
        answer: "Government schemes do not ask for money to approve your application. If a centre charges a service fee for helping with a form, ask for a receipt."
    ),
    FAQItem(
        id: "wrongdocs",
        question: "What if my documents have wrong details?",
        answer: "Names, birth dates or addresses that do not match across documents can delay your application. Get them corrected at the issuing office before applying."
    ),
    FAQItem(
        id: "many",
        question: "Can I get more than one scheme?",
        answer: "Many schemes are separate, so you may be able to apply for more than one. Check each scheme's rules."
    ),
    FAQItem(
        id: "state",
        question: "Why do some amounts differ by state?",
        answer: "Some schemes, such as pensions, are added to by state governments, so the amount can differ from state to state."
    ),
    FAQItem(
        id: "language",
        question: "How do I change the language?",
        answer: "Use the language buttons at the top of the screen to switch between English, Hindi and Gujarati."
    )
]

// MARK: - Places to get help in person

let helpPlaces: [HelpPlace] = [
    HelpPlace(
        symbol: "person.3",
        title: "Gram Panchayat / CSC Kendra",
        detail: "Help with online forms and many government services."
    ),
    HelpPlace(
        symbol: "building.columns",
        title: "Bank branch",
        detail: "Jan Dhan accounts, Atal Pension Yojana and Mudra loans."
    ),
    HelpPlace(
        symbol: "building.2",
        title: "Taluka / District office",
        detail: "Income certificates, ration cards and BPL records."
    ),
    HelpPlace(
        symbol: "envelope",
        title: "Post office",
        detail: "Sukanya Samriddhi accounts and other savings schemes."
    ),
    HelpPlace(
        symbol: "cross.case",
        title: "Government hospital",
        detail: "Disability certificates and Ayushman Bharat enquiries."
    )
]

// MARK: - How to get common documents

let docGuides: [DocGuide] = [
    DocGuide(
        name: "Aadhaar card",
        symbol: "person.text.rectangle",
        whereToGet: "Visit an Aadhaar enrolment centre. Details can also be updated at a CSC Kendra or on the UIDAI website.",
        tip: "Keep your mobile number linked to Aadhaar, since OTPs are sent to it."
    ),
    DocGuide(
        name: "Ration card",
        symbol: "list.clipboard",
        whereToGet: "Apply at your Mamlatdar / Taluka office or through a CSC Kendra.",
        tip: "Keep the Aadhaar details of all family members ready."
    ),
    DocGuide(
        name: "Income certificate",
        symbol: "doc.text",
        whereToGet: "Apply at your Mamlatdar / Taluka office or through a CSC Kendra.",
        tip: "Income certificates are usually valid for a limited time, so check the date before applying."
    ),
    DocGuide(
        name: "Income or BPL proof",
        symbol: "doc.plaintext",
        whereToGet: "Ask your Gram Panchayat or Taluka office for your BPL or income record.",
        tip: "Check that the name matches your Aadhaar."
    ),
    DocGuide(
        name: "Disability certificate",
        symbol: "figure.roll",
        whereToGet: "Get assessed at a government hospital or medical board. The certificate is issued by the authorised office.",
        tip: "Carry your past medical reports with you."
    ),
    DocGuide(
        name: "Husband's death certificate",
        symbol: "heart",
        whereToGet: "Apply at the Gram Panchayat or municipal office where the death was registered.",
        tip: "If the death was never registered, ask the office what steps are needed."
    ),
    DocGuide(
        name: "Land records",
        symbol: "leaf",
        whereToGet: "Ask at the village revenue office, or use your state's online land records portal.",
        tip: "Make sure your name is correct on the record."
    ),
    DocGuide(
        name: "Bank account details",
        symbol: "building.columns",
        whereToGet: "Ask your bank for a passbook copy or a cancelled cheque.",
        tip: "Many schemes pay directly into this account, so keep it active and in your own name."
    ),
    DocGuide(
        name: "Age proof",
        symbol: "calendar",
        whereToGet: "Use a birth certificate, school leaving certificate or Aadhaar, as the scheme accepts.",
        tip: "Check the date of birth is the same on every document."
    )
]

// MARK: - Glossary

let glossaryItems: [GlossaryItem] = [
    GlossaryItem(term: "Aadhaar", meaning: "A 12-digit identity number issued by UIDAI."),
    GlossaryItem(term: "BPL", meaning: "Below Poverty Line. A government list used to decide who gets some benefits."),
    GlossaryItem(term: "CSC", meaning: "Common Service Centre. A local centre that helps with government services and online forms."),
    GlossaryItem(term: "DBT", meaning: "Direct Benefit Transfer. Scheme money sent straight to your bank account."),
    GlossaryItem(term: "KYC", meaning: "Know Your Customer. An identity check done by banks, usually with Aadhaar."),
    GlossaryItem(term: "Lakh", meaning: "One lakh is 1,00,000 (one hundred thousand)."),
    GlossaryItem(term: "Subsidy", meaning: "Money the government pays to reduce what you have to spend."),
    GlossaryItem(term: "Instalment", meaning: "One part of a payment that is made in several parts.")
]

// MARK: - Translations (English, Hindi, Gujarati)
// Added to the main table in Translations.swift.

let helpRows: [TranslationRow] = [
    // Screen text
    ("HELP DESK", "सहायता केंद्र", "સહાય કેન્દ્ર"),
    ("How can we help?", "हम कैसे मदद कर सकते हैं?", "અમે કેવી રીતે મદદ કરી શકીએ?"),
    ("Answers, tips and places to get help with schemes.", "योजनाओं में मदद के लिए जवाब, सुझाव और जगहें।", "યોજનાઓમાં મદદ માટે જવાબો, સૂચનો અને સ્થળો."),
    ("Stay safe from scams", "धोखाधड़ी से सावधान रहें", "છેતરપિંડીથી સાવધ રહો"),
    ("Common questions", "आम सवाल", "સામાન્ય પ્રશ્નો"),
    ("Tap a question to see the answer", "जवाब देखने के लिए सवाल पर टैप करें", "જવાબ જોવા માટે પ્રશ્ન પર ટેપ કરો"),
    ("Get help in person", "सामने जाकर मदद पाएं", "રૂબરૂ મદદ મેળવો"),
    ("Places that can help you apply", "आवेदन में मदद करने वाली जगहें", "અરજીમાં મદદ કરતાં સ્થળો"),
    ("How to get your documents", "अपने दस्तावेज़ कैसे बनवाएं", "તમારા દસ્તાવેજો કેવી રીતે મેળવવા"),
    ("Tap a document to see where to get it", "कहाँ से मिलेगा यह देखने के लिए दस्तावेज़ पर टैप करें", "ક્યાંથી મળશે તે જોવા માટે દસ્તાવેજ પર ટેપ કરો"),
    ("Where to get it", "कहाँ से मिलेगा", "ક્યાંથી મળશે"),
    ("Glossary", "शब्दावली", "શબ્દાવલી"),
    ("Simple meanings of common words", "आम शब्दों के आसान अर्थ", "સામાન્ય શબ્દોના સરળ અર્થ"),
    ("Not sure which schemes suit you?", "पक्का नहीं कि कौन सी योजनाएं आपके लिए हैं?", "ખાતરી નથી કે કઈ યોજનાઓ તમારા માટે છે?"),
    ("Find schemes for me", "मेरे लिए योजनाएं खोजें", "મારા માટે યોજનાઓ શોધો"),
    ("Help Desk information is general. Rules and offices can differ by state.", "सहायता केंद्र की जानकारी सामान्य है। नियम और कार्यालय राज्य के अनुसार अलग हो सकते हैं।", "સહાય કેન્દ્રની માહિતી સામાન્ય છે. નિયમો અને કચેરીઓ રાજ્ય પ્રમાણે અલગ હોઈ શકે છે."),

    // Scam tips
    ("Never share your OTP, PIN or password with anyone.", "अपना OTP, पिन या पासवर्ड किसी के साथ साझा न करें।", "તમારો OTP, પિન કે પાસવર્ડ કોઈની સાથે શેર ન કરો."),
    ("No one can guarantee approval of a scheme for a fee.", "कोई भी पैसे लेकर योजना की मंज़ूरी की गारंटी नहीं दे सकता।", "કોઈ પણ પૈસા લઈને યોજનાની મંજૂરીની ગેરંટી આપી શકતું નથી."),
    ("Check that a website is official before entering personal details. Most government sites end in .gov.in or .nic.in.", "व्यक्तिगत जानकारी डालने से पहले जाँच लें कि वेबसाइट आधिकारिक है। ज़्यादातर सरकारी साइटें .gov.in या .nic.in पर खत्म होती हैं।", "અંગત માહિતી નાખતા પહેલાં ચકાસો કે વેબસાઇટ સત્તાવાર છે. મોટાભાગની સરકારી સાઇટ .gov.in કે .nic.in પર પૂરી થાય છે."),

    // FAQ questions and answers
    ("Is my data saved?", "क्या मेरा डेटा सेव होता है?", "શું મારો ડેટા સાચવાય છે?"),
    ("No. Your answers are only used to find matches and are not saved.", "नहीं। आपके जवाब केवल योजनाएं खोजने के लिए इस्तेमाल होते हैं और सेव नहीं किए जाते।", "ના. તમારા જવાબો ફક્ત યોજનાઓ શોધવા માટે વપરાય છે અને સાચવવામાં આવતા નથી."),
    ("Does 'Worth checking' mean I am eligible?", "क्या 'देखने लायक' का मतलब है कि मैं पात्र हूँ?", "શું 'જોવા જેવી' નો અર્થ એ છે કે હું પાત્ર છું?"),
    ("No. It means the scheme may suit you based on your answers. The final decision is made by the scheme's authorities, so check the official rules.", "नहीं। इसका मतलब है कि आपके जवाबों के आधार पर यह योजना आपके लिए उपयुक्त हो सकती है। अंतिम निर्णय योजना के अधिकारी लेते हैं, इसलिए आधिकारिक नियम देखें।", "ના. તેનો અર્થ એ છે કે તમારા જવાબોના આધારે આ યોજના તમને અનુકૂળ હોઈ શકે છે. અંતિમ નિર્ણય યોજનાના અધિકારીઓ લે છે, તેથી સત્તાવાર નિયમો તપાસો."),
    ("Why did I get no matches, or fewer than I expected?", "मुझे कोई योजना क्यों नहीं मिली, या उम्मीद से कम क्यों मिलीं?", "મને કોઈ યોજના કેમ ન મળી, અથવા અપેક્ષા કરતાં ઓછી કેમ મળી?"),
    ("Matches depend on the answers you gave. Try changing your age, occupation or income range, or ask at your nearest Gram Panchayat / CSC Kendra.", "योजनाएं आपके दिए जवाबों पर निर्भर करती हैं। अपनी आयु, व्यवसाय या आय सीमा बदलकर देखें, या अपनी नज़दीकी ग्राम पंचायत / सीएससी केंद्र में पूछें।", "યોજનાઓ તમે આપેલા જવાબો પર આધાર રાખે છે. તમારી ઉંમર, વ્યવસાય કે આવક શ્રેણી બદલીને જુઓ, અથવા તમારી નજીકની ગ્રામ પંચાયત / CSC કેન્દ્રમાં પૂછો."),
    ("How do I apply for a scheme?", "मैं योजना के लिए आवेदन कैसे करूं?", "હું યોજના માટે અરજી કેવી રીતે કરું?"),
    ("Open the scheme, check the documents checklist, then apply on the official website or visit your nearest CSC Kendra or government office.", "योजना खोलें, दस्तावेज़ चेकलिस्ट देखें, फिर आधिकारिक वेबसाइट पर आवेदन करें या अपने नज़दीकी सीएससी केंद्र या सरकारी कार्यालय जाएँ।", "યોજના ખોલો, દસ્તાવેજ ચેકલિસ્ટ તપાસો, પછી સત્તાવાર વેબસાઇટ પર અરજી કરો અથવા તમારા નજીકના CSC કેન્દ્ર કે સરકારી કચેરીની મુલાકાત લો."),
    ("Do I have to pay to apply?", "क्या आवेदन के लिए पैसे देने होंगे?", "શું અરજી કરવા માટે પૈસા આપવા પડશે?"),
    ("Government schemes do not ask for money to approve your application. If a centre charges a service fee for helping with a form, ask for a receipt.", "सरकारी योजनाएं आपका आवेदन मंज़ूर करने के लिए पैसे नहीं मांगतीं। अगर कोई केंद्र फॉर्म भरने में मदद के लिए सेवा शुल्क लेता है, तो रसीद माँगें।", "સરકારી યોજનાઓ તમારી અરજી મંજૂર કરવા માટે પૈસા માંગતી નથી. જો કોઈ કેન્દ્ર ફોર્મ ભરવામાં મદદ માટે સેવા ફી લે, તો રસીદ માંગો."),
    ("What if my documents have wrong details?", "अगर मेरे दस्तावेज़ों में गलत जानकारी हो तो?", "જો મારા દસ્તાવેજોમાં ખોટી વિગતો હોય તો?"),
    ("Names, birth dates or addresses that do not match across documents can delay your application. Get them corrected at the issuing office before applying.", "दस्तावेज़ों में नाम, जन्मतिथि या पता मेल न खाने से आवेदन में देरी हो सकती है। आवेदन से पहले उन्हें जारी करने वाले कार्यालय में सुधरवा लें।", "દસ્તાવેજોમાં નામ, જન્મતારીખ કે સરનામું મેળ ન ખાય તો અરજીમાં વિલંબ થઈ શકે છે. અરજી કરતા પહેલાં તે જારી કરનાર કચેરીમાં સુધારી લો."),
    ("Can I get more than one scheme?", "क्या मुझे एक से ज़्यादा योजनाओं का लाभ मिल सकता है?", "શું મને એક કરતાં વધુ યોજનાનો લાભ મળી શકે?"),
    ("Many schemes are separate, so you may be able to apply for more than one. Check each scheme's rules.", "कई योजनाएं अलग-अलग होती हैं, इसलिए आप एक से ज़्यादा के लिए आवेदन कर सकते हैं। हर योजना के नियम देखें।", "ઘણી યોજનાઓ અલગ-અલગ હોય છે, તેથી તમે એક કરતાં વધુ માટે અરજી કરી શકો છો. દરેક યોજનાના નિયમો તપાસો."),
    ("Why do some amounts differ by state?", "कुछ राशियाँ राज्य के अनुसार अलग क्यों होती हैं?", "કેટલીક રકમ રાજ્ય પ્રમાણે અલગ કેમ હોય છે?"),
    ("Some schemes, such as pensions, are added to by state governments, so the amount can differ from state to state.", "पेंशन जैसी कुछ योजनाओं में राज्य सरकारें भी राशि जोड़ती हैं, इसलिए राशि हर राज्य में अलग हो सकती है।", "પેન્શન જેવી કેટલીક યોજનાઓમાં રાજ્ય સરકારો પણ રકમ ઉમેરે છે, તેથી રકમ દરેક રાજ્યમાં અલગ હોઈ શકે છે."),
    ("How do I change the language?", "मैं भाषा कैसे बदलूं?", "હું ભાષા કેવી રીતે બદલું?"),
    ("Use the language buttons at the top of the screen to switch between English, Hindi and Gujarati.", "अंग्रेज़ी, हिन्दी और गुजराती के बीच बदलने के लिए स्क्रीन के ऊपर भाषा बटन इस्तेमाल करें।", "અંગ્રેજી, હિન્દી અને ગુજરાતી વચ્ચે બદલવા માટે સ્ક્રીનની ઉપરના ભાષા બટનનો ઉપયોગ કરો."),

    // Places to get help
    ("Gram Panchayat / CSC Kendra", "ग्राम पंचायत / सीएससी केंद्र", "ગ્રામ પંચાયત / CSC કેન્દ્ર"),
    ("Help with online forms and many government services.", "ऑनलाइन फॉर्म और कई सरकारी सेवाओं में मदद।", "ઓનલાઇન ફોર્મ અને ઘણી સરકારી સેવાઓમાં મદદ."),
    ("Bank branch", "बैंक शाखा", "બેંક શાખા"),
    ("Jan Dhan accounts, Atal Pension Yojana and Mudra loans.", "जन धन खाते, अटल पेंशन योजना और मुद्रा ऋण।", "જન ધન ખાતાં, અટલ પેન્શન યોજના અને મુદ્રા લોન."),
    ("Taluka / District office", "तालुका / जिला कार्यालय", "તાલુકા / જિલ્લા કચેરી"),
    ("Income certificates, ration cards and BPL records.", "आय प्रमाण पत्र, राशन कार्ड और बीपीएल रिकॉर्ड।", "આવકનાં પ્રમાણપત્રો, રેશન કાર્ડ અને બીપીએલ રેકોર્ડ."),
    ("Post office", "डाकघर", "પોસ્ટ ઓફિસ"),
    ("Sukanya Samriddhi accounts and other savings schemes.", "सुकन्या समृद्धि खाते और अन्य बचत योजनाएं।", "સુકન્યા સમૃદ્ધિ ખાતાં અને અન્ય બચત યોજનાઓ."),
    ("Government hospital", "सरकारी अस्पताल", "સરકારી હોસ્પિટલ"),
    ("Disability certificates and Ayushman Bharat enquiries.", "दिव्यांगता प्रमाण पत्र और आयुष्मान भारत की पूछताछ।", "દિવ્યાંગતા પ્રમાણપત્રો અને આયુષ્માન ભારતની પૂછપરછ."),

    // Document guide
    ("Visit an Aadhaar enrolment centre. Details can also be updated at a CSC Kendra or on the UIDAI website.", "आधार नामांकन केंद्र पर जाएँ। विवरण सीएससी केंद्र पर या UIDAI वेबसाइट पर भी अपडेट हो सकते हैं।", "આધાર નોંધણી કેન્દ્રની મુલાકાત લો. વિગતો CSC કેન્દ્ર પર અથવા UIDAI વેબસાઇટ પર પણ અપડેટ થઈ શકે છે."),
    ("Keep your mobile number linked to Aadhaar, since OTPs are sent to it.", "अपना मोबाइल नंबर आधार से जुड़ा रखें, क्योंकि OTP उसी पर आते हैं।", "તમારો મોબાઇલ નંબર આધાર સાથે જોડાયેલો રાખો, કારણ કે OTP તેના પર આવે છે."),
    ("Apply at your Mamlatdar / Taluka office or through a CSC Kendra.", "अपने मामलतदार / तालुका कार्यालय में या सीएससी केंद्र के माध्यम से आवेदन करें।", "તમારી મામલતદાર / તાલુકા કચેરીમાં અથવા CSC કેન્દ્ર મારફતે અરજી કરો."),
    ("Keep the Aadhaar details of all family members ready.", "परिवार के सभी सदस्यों के आधार विवरण तैयार रखें।", "પરિવારના બધા સભ્યોની આધાર વિગતો તૈયાર રાખો."),
    ("Income certificates are usually valid for a limited time, so check the date before applying.", "आय प्रमाण पत्र आमतौर पर सीमित समय के लिए मान्य होते हैं, इसलिए आवेदन से पहले तारीख जाँच लें।", "આવકનાં પ્રમાણપત્રો સામાન્ય રીતે મર્યાદિત સમય માટે માન્ય હોય છે, તેથી અરજી પહેલાં તારીખ તપાસો."),
    ("Ask your Gram Panchayat or Taluka office for your BPL or income record.", "अपनी ग्राम पंचायत या तालुका कार्यालय से अपना बीपीएल या आय रिकॉर्ड माँगें।", "તમારી ગ્રામ પંચાયત કે તાલુકા કચેરીમાંથી તમારો બીપીએલ કે આવકનો રેકોર્ડ માંગો."),
    ("Check that the name matches your Aadhaar.", "जाँच लें कि नाम आपके आधार से मेल खाता है।", "ચકાસો કે નામ તમારા આધાર સાથે મેળ ખાય છે."),
    ("Get assessed at a government hospital or medical board. The certificate is issued by the authorised office.", "सरकारी अस्पताल या मेडिकल बोर्ड में जाँच करवाएँ। प्रमाण पत्र अधिकृत कार्यालय द्वारा जारी किया जाता है।", "સરકારી હોસ્પિટલ કે મેડિકલ બોર્ડમાં તપાસ કરાવો. પ્રમાણપત્ર અધિકૃત કચેરી દ્વારા આપવામાં આવે છે."),
    ("Carry your past medical reports with you.", "अपनी पुरानी मेडिकल रिपोर्ट साथ ले जाएँ।", "તમારા જૂના મેડિકલ રિપોર્ટ સાથે રાખો."),
    ("Apply at the Gram Panchayat or municipal office where the death was registered.", "जिस ग्राम पंचायत या नगरपालिका कार्यालय में मृत्यु दर्ज हुई थी, वहाँ आवेदन करें।", "જ્યાં મૃત્યુની નોંધ થઈ હતી તે ગ્રામ પંચાયત કે નગરપાલિકા કચેરીમાં અરજી કરો."),
    ("If the death was never registered, ask the office what steps are needed.", "अगर मृत्यु दर्ज नहीं हुई थी, तो कार्यालय से पूछें कि कौन से कदम ज़रूरी हैं।", "જો મૃત્યુની નોંધ થઈ ન હોય, તો કચેરીને પૂછો કે કયા પગલાં જરૂરી છે."),
    ("Ask at the village revenue office, or use your state's online land records portal.", "गाँव के राजस्व कार्यालय में पूछें, या अपने राज्य का ऑनलाइन भूमि रिकॉर्ड पोर्टल इस्तेमाल करें।", "ગામની મહેસૂલ કચેરીમાં પૂછો, અથવા તમારા રાજ્યના ઓનલાઇન જમીન રેકોર્ડ પોર્ટલનો ઉપયોગ કરો."),
    ("Make sure your name is correct on the record.", "सुनिश्चित करें कि रिकॉर्ड में आपका नाम सही है।", "ખાતરી કરો કે રેકોર્ડમાં તમારું નામ સાચું છે."),
    ("Ask your bank for a passbook copy or a cancelled cheque.", "अपने बैंक से पासबुक की कॉपी या रद्द चेक माँगें।", "તમારી બેંક પાસેથી પાસબુકની નકલ કે રદ કરેલો ચેક માંગો."),
    ("Many schemes pay directly into this account, so keep it active and in your own name.", "कई योजनाएं सीधे इसी खाते में पैसे भेजती हैं, इसलिए इसे चालू और अपने नाम पर रखें।", "ઘણી યોજનાઓ સીધા આ ખાતામાં પૈસા મોકલે છે, તેથી તેને ચાલુ અને તમારા પોતાના નામે રાખો."),
    ("Use a birth certificate, school leaving certificate or Aadhaar, as the scheme accepts.", "जन्म प्रमाण पत्र, स्कूल छोड़ने का प्रमाण पत्र या आधार का उपयोग करें, जैसा योजना स्वीकार करे।", "જન્મ પ્રમાણપત્ર, શાળા છોડ્યાનું પ્રમાણપત્ર કે આધારનો ઉપયોગ કરો, યોજના જે સ્વીકારે તે મુજબ."),
    ("Check the date of birth is the same on every document.", "जाँच लें कि हर दस्तावेज़ में जन्मतिथि एक जैसी है।", "ચકાસો કે દરેક દસ્તાવેજમાં જન્મતારીખ એકસરખી છે."),

    // Glossary
    ("Aadhaar", "आधार", "આધાર"),
    ("A 12-digit identity number issued by UIDAI.", "UIDAI द्वारा जारी 12 अंकों की पहचान संख्या।", "UIDAI દ્વારા અપાતો 12 અંકનો ઓળખ નંબર."),
    ("BPL", "बीपीएल", "બીપીએલ"),
    ("Below Poverty Line. A government list used to decide who gets some benefits.", "गरीबी रेखा से नीचे। कुछ लाभ किसे मिलेंगे, यह तय करने के लिए इस्तेमाल होने वाली सरकारी सूची।", "ગરીબી રેખા નીચે. કેટલાક લાભ કોને મળે તે નક્કી કરવા માટે વપરાતી સરકારી યાદી."),
    ("CSC", "सीएससी", "CSC"),
    ("Common Service Centre. A local centre that helps with government services and online forms.", "कॉमन सर्विस सेंटर। सरकारी सेवाओं और ऑनलाइन फॉर्म में मदद करने वाला स्थानीय केंद्र।", "કોમન સર્વિસ સેન્ટર. સરકારી સેવાઓ અને ઓનલાઇન ફોર્મમાં મદદ કરતું સ્થાનિક કેન્દ્ર."),
    ("DBT", "DBT", "DBT"),
    ("Direct Benefit Transfer. Scheme money sent straight to your bank account.", "प्रत्यक्ष लाभ अंतरण। योजना का पैसा सीधे आपके बैंक खाते में भेजना।", "ડાયરેક્ટ બેનિફિટ ટ્રાન્સફર. યોજનાના પૈસા સીધા તમારા બેંક ખાતામાં મોકલવા."),
    ("KYC", "KYC", "KYC"),
    ("Know Your Customer. An identity check done by banks, usually with Aadhaar.", "अपने ग्राहक को जानें। बैंकों द्वारा की जाने वाली पहचान जाँच, आमतौर पर आधार से।", "તમારા ગ્રાહકને ઓળખો. બેંકો દ્વારા કરવામાં આવતી ઓળખ ચકાસણી, સામાન્ય રીતે આધારથી."),
    ("Lakh", "लाख", "લાખ"),
    ("One lakh is 1,00,000 (one hundred thousand).", "एक लाख यानी 1,00,000 (सौ हज़ार)।", "એક લાખ એટલે 1,00,000 (સો હજાર)."),
    ("Subsidy", "सब्सिडी", "સબસિડી"),
    ("Money the government pays to reduce what you have to spend.", "सरकार द्वारा दिया गया पैसा जिससे आपका खर्च कम हो।", "સરકાર દ્વારા અપાતા પૈસા જેનાથી તમારો ખર્ચ ઘટે."),
    ("Instalment", "किस्त", "હપ્તો"),
    ("One part of a payment that is made in several parts.", "कई हिस्सों में होने वाले भुगतान का एक हिस्सा।", "ઘણા ભાગમાં થતી ચુકવણીનો એક ભાગ.")
]

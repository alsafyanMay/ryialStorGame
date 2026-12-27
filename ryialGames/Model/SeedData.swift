import Foundation

struct RoundRow {
    var level: Int
    var number: Int
    var type: String
    var question = ""
    var options: [String] = []
    var answer = ""
    var products: [String] = []
    var count = 1
    var instruction = ""
    var hint = ""
    var explanation = ""
    var money: Double? = nil
}

enum SeedData {
    // (الاسم، القسم، السعر، الصورة)
    static let products: [(String, String, Double, String)] = [
        ("موية", "الثلاجة", 1, "water"),
        ("شاني", "الثلاجة", 3, "shani"),
        ("شيبس", "الحلويات", 5, "lays_mango"),
        ("ليز كاتشب", "الحلويات", 1.5, "lays_ketchup"),
    ]

    // (القيمة، الصورة)
    static let money: [(Double, String)] = [
        (1, "riyal_1"),
        (5, "riyal_5"),
        (10, "riyal_10"),
    ]

    static let levels = [
        "عدّ معي",
        "ادفع بريال زيادة",
        "أغلى أو أرخص؟",
        "اعرف الريال",
        "يلا نروح البقالة",
    ]

    // (رقم المستوى، الاسم، النص، الملف)
    static let voices: [(Int, String, String, String)] = [
        (1, "lvl1_intro", "هيا نعد", "lvl1_intro"),
    ]

    static let rounds: [RoundRow] = [
        RoundRow(level: 1, number: 1, type: "count", question: "كم العدد؟",
                 options: ["3", "4"], answer: "4", products: ["موية"], count: 4),
        RoundRow(level: 3, number: 1, type: "compare", question: "وش الأرخص؟",
                 answer: "شاني", products: ["شيبس", "شاني"]),
    ]
}

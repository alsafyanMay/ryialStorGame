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
        ("موية", "الثلاجة", 1, "l5_nova_water"),
        ("شاني", "الثلاجة", 3, "l5_shani"),
        ("شيبس", "الحلويات", 5, "l5_lays_mango"),
        ("ليز كاتشب", "الحلويات", 1.5, "l5_lays_ketchup"),
        // أسعار تقريبية، تتعدل من هنا
        ("كولا", "الثلاجة", 2.5, "l5_kinza_cola"),
        ("ليمون", "الثلاجة", 2.5, "l5_kinza_lemon"),
        ("قهوة كراميل", "الثلاجة", 5, "l5_galaxy_caramel"),
        ("قهوة باردة", "الثلاجة", 4.5, "l5_landessa"),
        ("شيبس أعشاب", "الحلويات", 3.5, "l5_lays_forno"),
        ("شوكولاتة", "الحلويات", 4, "l5_galaxy"),
        ("كيت كات", "الحلويات", 1.5, "l5_kitkat"),
        ("أوريو", "الحلويات", 5.5, "l5_oreo"),
        ("كندر", "الحلويات", 4, "l5_kinder_joy"),
        ("خبز", "الخبز", 2, "l5_bread_alhatab"),
        ("توست أبيض", "الخبز", 3.5, "l5_toast_white"),
        ("توست حليب", "الخبز", 4.5, "l5_toast_milk"),
    ]

    // (القيمة، الصورة)
    static let money: [(Double, String)] = [
        (1, "riyal_1"),
        (2, "riyal_2"),
        (5, "riyal_5"),
        (10, "riyal_10"),
        (50, "riyal_50"),
        (100, "riyal_100"),
        (200, "riyal_200"),
        (500, "riyal_500"),
    ]

    static let levels = [
        "عدّ معي",
        "اعرف الريال",
        "أغلى أو أرخص؟",
        "ادفع بريال زيادة",
        "يلا نروح البقالة",
    ]

    // (رقم المستوى، الاسم، النص، الملف)
    static let voices: [(Int?, String, String, String)] = [
        (nil, "lvl1_intro_boy", "أهلاً يا بطل! يلا نجهّز فلوسنا، لأن مهمتك الحين هي عدّ معي. اضغط يلا نبدأ.", "level1-for-boy"),
        (nil, "lvl1_intro_girl", "أهلاً يا بطلة! يلا نجهّز فلوسنا، لأن مهمتك الحين هي عدّ معي. اضغط يلا نبدأ.", "level1-for-girl"),
        (nil, "lvl2_intro", "كفو! الحين نتعرف على الريال. اضغط يلا نبدأ.", "level2-starting"),
        (nil, "lvl3_intro", "يا سلام! الحين نشوف وش الأغلى ووش الأرخص. اضغط يلا نبدأ.", "level3-starting"),
        (nil, "lvl4_intro", "بطل! الحين نتدرب ندفع بريال زيادة. اضغط يلا نبدأ.", "level4-starting"),
        (nil, "lvl5_intro", "مبدع! وصلنا لآخر مهمة: السلة. اضغط يلا نبدأ.", "level5-starting"),

        // المستوى ٤: ادفع بريال زيادة
        (4, "lvl4_round1_q", "الشيبس بريال ونص. كم ندفع؟", "level4-round1-q"),
        (4, "lvl4_round1_right", "صح! أحسنت. دفعنا ريالين.", "level4-round1-right"),
        (4, "lvl4_round1_wrong", "هذي أكثر من السعر. نبي ريالين بس، نجرب مرة ثانية.", "level4-round1-wrong"),
        (4, "lvl4_round2_q", "الشيبس بريالين ونص. كم ندفع؟", "level4-round2-q"),
        (4, "lvl4_round2_right", "صح! أحسنت. دفعنا ثلاث ريالات.", "level4-round2-right"),
        (4, "lvl4_round2_wrong", "هذي أكثر من السعر. نبي ثلاث ريالات بس، نجرب مرة ثانية.", "level4-round2-wrong"),
        (4, "lvl4_round3_q", "الشيبس بثلاث ريالات ونص. كم ندفع؟", "level4-round3-q"),
        (4, "lvl4_round3_right", "صح! أحسنت. دفعنا أربع ريالات.", "level4-round3-right"),
        (4, "lvl4_round3_wrong", "هذي أكثر من السعر. نبي أربع ريالات بس، نجرب مرة ثانية.", "level4-round3-wrong"),
        (4, "lvl4_round4_q", "الشيبس بأربع ريالات ونص. كم ندفع؟", "level4-round4-q"),
        (4, "lvl4_round4_right", "صح! أحسنت. دفعنا خمس ريالات.", "level4-round4-right"),
        (4, "lvl4_round4_wrong", "هذي أكثر من السعر. نبي خمس ريالات بس، نجرب مرة ثانية.", "level4-round4-wrong"),
    ]

    static let rounds: [RoundRow] = [
        RoundRow(level: 1, number: 1, type: "count", question: "كم العدد؟",
                 options: ["3", "4"], answer: "4", products: ["موية"], count: 4),
        RoundRow(level: 3, number: 1, type: "compare", question: "وش الأرخص؟",
                 answer: "شاني", products: ["شيبس", "شاني"]),
    ]
}

//
//  LevelStars.swift
//  ryialGames
//
//  نجوم المستوى حسب الأغلاط. نفس القاعدة لكل الألعاب، وتتعدل من هنا بس.
//

nonisolated enum LevelStars {

    /// بدون غلط ٣، غلطة أو غلطتين ٢، أكثر من كذا ١. ما فيه صفر، لأنها خلصت المستوى.
    static func count(mistakes: Int) -> Int {
        switch mistakes {
        case ...0: return 3
        case 1...2: return 2
        default: return 1
        }
    }
}

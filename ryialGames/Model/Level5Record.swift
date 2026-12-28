import Foundation

/// اللي ينحفظ على الجهاز للمستوى ٥.
nonisolated struct Level5Record: Codable, Equatable {
    /// كم مرة خلصت كل المراحل.
    var timesCompleted = 0
    var totalMistakes = 0
    /// أغلاط اللعبة الحالية من أول مرحلة، ومنها النجوم.
    var levelMistakes = 0
    /// أقل عدد أخطاء في مرحلة.
    var bestMistakes: Int?
    var lastCompletedAt: Date?
    /// المرحلة اللي عليها الدور.
    var stage = BasketGame.Stage.one
    /// لعبة ما خلصت، نكمل منها لو انقفل التطبيق.
    var savedGame: BasketGame?

    init() {}

    /// إذا اللعبة المحفوظة من نسخة قديمة نتركها، بس ما نضيّع باقي السجل.
    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        timesCompleted = try values.decode(Int.self, forKey: .timesCompleted)
        totalMistakes = try values.decode(Int.self, forKey: .totalMistakes)
        levelMistakes = try values.decodeIfPresent(Int.self, forKey: .levelMistakes) ?? 0
        bestMistakes = try values.decodeIfPresent(Int.self, forKey: .bestMistakes)
        lastCompletedAt = try values.decodeIfPresent(Date.self, forKey: .lastCompletedAt)
        stage = (try? values.decode(BasketGame.Stage.self, forKey: .stage)) ?? .one
        savedGame = try? values.decodeIfPresent(BasketGame.self, forKey: .savedGame)
    }

    mutating func recordCompletion(of game: BasketGame, at date: Date) {
        // المستوى يخلص مع آخر مرحلة، وبعدها نرجع للأولى.
        if game.stage.next == nil { timesCompleted += 1 }
        levelMistakes = game.mistakes + (game.stage == .one ? 0 : levelMistakes)
        stage = game.stage.next ?? .one
        totalMistakes += game.mistakes
        bestMistakes = min(bestMistakes ?? game.mistakes, game.mistakes)
        lastCompletedAt = date
        savedGame = nil
    }
}

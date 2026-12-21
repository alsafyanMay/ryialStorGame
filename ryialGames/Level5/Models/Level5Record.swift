import Foundation

/// اللي ينحفظ على الجهاز للمستوى ٥.
nonisolated struct Level5Record: Codable, Equatable {
    var timesCompleted = 0
    var totalMistakes = 0
    /// أقل عدد أخطاء في لعبة كاملة.
    var bestMistakes: Int?
    var lastCompletedAt: Date?
    /// لعبة ما خلصت، نكمل منها لو انقفل التطبيق.
    var savedGame: BasketGame?

    mutating func recordCompletion(of game: BasketGame, at date: Date) {
        timesCompleted += 1
        totalMistakes += game.mistakes
        bestMistakes = min(bestMistakes ?? game.mistakes, game.mistakes)
        lastCompletedAt = date
        savedGame = nil
    }
}

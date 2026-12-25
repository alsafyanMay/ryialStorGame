import Foundation
import SwiftData

@Model
final class Round {
    @Attribute(.unique) var id: UUID
    var lvlId: UUID
    var number: Int
    var hint: String
    var correctAnswer: String
    var isCompleted: Bool = false

    @Relationship(inverse: \Level.rounds)
    var level: Level?

    @Relationship(deleteRule: .nullify)
    var products: [Product] = []

    init(
        id: UUID = UUID(),
        lvlId: UUID,
        number: Int,
        hint: String,
        correctAnswer: String,
        level: Level? = nil
    ) {
        self.id = id
        self.lvlId = lvlId
        self.number = number
        self.hint = hint
        self.correctAnswer = correctAnswer
        self.level = level
    }
}

import SwiftData
import Foundation

@Model
final class Level {
    @Attribute(.unique) var id: UUID
    var title: String
    var order: Int
    var prompt: String

    @Relationship(deleteRule: .cascade)
    var rounds: [Round] = []

    @Relationship(deleteRule: .cascade)
    var voices: [Voice] = []

    @Relationship(deleteRule: .cascade)
    var tracks: [LevelTrack] = []

    init(id: UUID = UUID(), title: String, order: Int, prompt: String) {
        self.id = id
        self.title = title
        self.order = order
        self.prompt = prompt
    }
}



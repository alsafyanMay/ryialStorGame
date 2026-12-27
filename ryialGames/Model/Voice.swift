import Foundation
import SwiftData

@Model
final class Voice {
    @Attribute(.unique) var id: UUID
    var levelId: UUID
    var key: String
    var text: String
    var audio: String

    @Relationship(inverse: \ParentProfile.voices)
    var parent: ParentProfile?

    @Relationship(inverse: \Level.voices)
    var level: Level?

    init(
        id: UUID = UUID(),
        levelId: UUID,
        key: String,
        text: String,
        audio: String,
        parent: ParentProfile? = nil,
        level: Level? = nil
    ) {
        self.id = id
        self.levelId = levelId
        self.key = key
        self.text = text
        self.audio = audio
        self.parent = parent
        self.level = level
    }
}

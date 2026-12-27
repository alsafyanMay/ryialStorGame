import Foundation
import SwiftData

@Model
final class Voice {
    @Attribute(.unique) var id: UUID
    var scope: String          // "global", "homepage", "wallet", "level"
    var levelId: UUID?         // nil للأصوات العامة أو الخاصة بالرئيسية/المحفظة
    var key: String            // مثال: "wallet_open", "home_welcome", "speaker_repeat"
    var text: String
    var audio: String          // اسم ملف الصوت أو مساره

    @Relationship(inverse: \ParentProfile.voices)
    var parent: ParentProfile?

    @Relationship(inverse: \Level.voices)
    var level: Level?

    init(
        id: UUID = UUID(),
        scope: String = "level",
        levelId: UUID? = nil,
        key: String,
        text: String,
        audio: String,
        parent: ParentProfile? = nil,
        level: Level? = nil
    ) {
        self.id = id
        self.scope = scope
        self.levelId = levelId
        self.key = key
        self.text = text
        self.audio = audio
        self.parent = parent
        self.level = level
    }
}

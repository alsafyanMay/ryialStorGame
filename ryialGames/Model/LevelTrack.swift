import Foundation
import SwiftData

@Model
final class LevelTrack {
    @Attribute(.unique) var id: UUID

    @Relationship(inverse: \Player.tracks)
    var player: Player?

    @Relationship(inverse: \Level.tracks)
    var level: Level?

    init(id: UUID = UUID(), player: Player? = nil, level: Level? = nil) {
        self.id = id
        self.player = player
        self.level = level
    }
}

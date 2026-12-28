import Foundation
import SwiftData

@Model
final class LevelTrack {
    @Attribute(.unique) var id: UUID
    var completedRounds: Int = 0 
    /// أحسن عدد نجوم أخذته في المستوى (من ١ إلى ٣).
    var stars: Int = 0

    @Relationship(inverse: \Player.tracks)
    var player: Player?

    @Relationship(inverse: \Level.tracks)
    var level: Level?

    init(
        id: UUID = UUID(),
        completedRounds: Int = 0,
        player: Player? = nil,
        level: Level? = nil
    ) {
        self.id = id
        self.completedRounds = completedRounds
        self.player = player
        self.level = level
    }
}

import SwiftData
import Foundation

@Model
final class Player {
    @Attribute(.unique) var id: UUID
    var name: String
    var gender: String
    var pic: String
    var completedRounds: Int

    @Relationship(inverse: \ParentProfile.players)
    var parent: ParentProfile?

    @Relationship(deleteRule: .cascade)
    var wallets: [Wallet] = []

    @Relationship(deleteRule: .cascade)
    var tracks: [LevelTrack] = []

    init(
        id: UUID = UUID(),
        name: String,
        gender: String,
        pic: String,
        completedRounds: Int = 0
    ) {
        self.id = id
        self.name = name
        self.gender = gender
        self.pic = pic
        self.completedRounds = completedRounds
    }
}

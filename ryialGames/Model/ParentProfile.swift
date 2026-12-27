import Foundation
import SwiftData

@Model
final class ParentProfile {
    @Attribute(.unique) var id: UUID
    var passcode: String

    @Relationship(deleteRule: .cascade)
    var players: [Player] = []

    @Relationship(deleteRule: .cascade)
    var voices: [Voice] = []

    init(id: UUID = UUID(), passcode: String) {
        self.id = id
        self.passcode = passcode
    }
}

import Foundation
import SwiftData

@Model
final class Money {
    @Attribute(.unique) var id: UUID
    var value: Double
    var image: String

    @Relationship(deleteRule: .nullify)
    var wallets: [Wallet] = []

    init(id: UUID = UUID(), value: Double, image: String) {
        self.id = id
        self.value = value
        self.image = image
    }
}

import Foundation
import SwiftData

@Model
final class Wallet {
    @Attribute(.unique) var id: UUID
    var moneyId: UUID
    var quantity: Int

    @Relationship(inverse: \Player.wallets)
    var player: Player?

    @Relationship(inverse: \Money.wallets)
    var money: Money?

    init(
        id: UUID = UUID(),
        moneyId: UUID,
        quantity: Int,
        player: Player? = nil,
        money: Money? = nil
    ) {
        self.id = id
        self.moneyId = moneyId
        self.quantity = quantity
        self.player = player
        self.money = money
    }
}





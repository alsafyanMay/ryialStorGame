import Foundation

// MODEL: the facts of the game.

/// One product to buy, and the money in the wallet.
struct NextRiyalRound {
    let name: String
    let imageName: String
    let priceInHalalas: Int // 250 = 2.5 riyals. Whole numbers are always exact.
    let wallet: [Money]

    var riyals: Int { priceInHalalas / 100 }
    var target: Int { riyals + 1 } // the "next riyal"

    static let all = [
        NextRiyalRound(name: "شيبس", imageName: "product_chips", priceInHalalas: 250,
                       wallet: [.five, .ten, .one, .one, .one]),
        NextRiyalRound(name: "عصير", imageName: "product_juice", priceInHalalas: 350,
                       wallet: [.five, .ten, .one, .one, .one, .one]),
        NextRiyalRound(name: "حليب", imageName: "product_milk", priceInHalalas: 150,
                       wallet: [.five, .ten, .one, .one, .one])
    ]
}

/// One coin or note. The id tells equal coins apart.
struct NextRiyalPiece: Identifiable, Equatable {
    let id: Int
    let money: Money
}

enum NextRiyalPhase {
    case paying  // not enough yet
    case tooMuch
    case correct
}

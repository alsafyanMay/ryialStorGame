import SwiftUI

/// رف كامل: كله ينضغط.
struct ShelfButton: View {
    let shelf: BasketGame.Shelf
    let highlighted: Bool
    let helpPresses: Int
    /// فيه الغرض اللي عليه الدور؟
    let isNext: Bool
    let action: () -> Void

    private struct Product {
        let image: String
        let x, y, width, height: CGFloat
        var rotation: Double = 0
    }

    private var originX: CGFloat {
        switch shelf {
        case .sweets: return 874
        case .bread: return 566
        case .fridge: return 258
        }
    }

    /// الإحداثيات من بداية الرف (x) وأعلى زره (y = 176).
    private var products: [Product] {
        switch shelf {
        case .sweets:
            return [Product(image: "lays_mango", x: 16, y: 100, width: 78, height: 113),
                    Product(image: "lays_ketchup", x: 99, y: 100, width: 81, height: 113),
                    Product(image: "lays_forno", x: 185, y: 100, width: 79, height: 113),
                    Product(image: "kinder_joy", x: 14, y: 333, width: 62, height: 84),
                    Product(image: "kitkat", x: 78, y: 384, width: 97, height: 33),
                    Product(image: "galaxy", x: 79, y: 323, width: 95, height: 62),
                    Product(image: "oreo", x: 178, y: 339, width: 89, height: 78)]
        case .bread:
            let breads = [2, 84, 161].map { Product(image: "bread_alhatab", x: $0 + 12, y: 308, width: 89, height: 105) }
            let white = [147, 111, 75].map {
                Product(image: "toast_white", x: 183, y: $0 - 18, width: 48.6, height: 122.3, rotation: -90) }
            let milk = [147, 111, 75].map {
                Product(image: "toast_milk", x: 58, y: $0 - 22, width: 50.8, height: 130.7, rotation: -90) }
            return breads + white + milk
        case .fridge:
            return [Product(image: "shani", x: 25, y: 105, width: 57, height: 108),
                    Product(image: "sun_cola", x: 96, y: 97, width: 45, height: 116),
                    Product(image: "kinza_cola", x: 155, y: 97, width: 44, height: 116),
                    Product(image: "kinza_lemon", x: 213, y: 97, width: 43, height: 116),
                    Product(image: "nova_water", x: 20, y: 271, width: 46, height: 146),
                    Product(image: "nova_water", x: 75, y: 271, width: 46, height: 146),
                    Product(image: "galaxy_caramel", x: 130, y: 301, width: 73, height: 116),
                    Product(image: "landessa", x: 213, y: 293, width: 48, height: 124)]
        }
    }

    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: 18).fill(L5.mid).place(0, 46, 282, 400)
                RoundedRectangle(cornerRadius: 10).fill(L5.tint).place(12, 58, 258, 376)
                board.place(12, 212, 258, 25)
                board.place(12, 416, 258, 25)
                ForEach(0..<products.count, id: \.self) { i in
                    let p = products[i]
                    L5Image(p.image)
                        .frame(width: p.width, height: p.height)
                        .rotationEffect(.degrees(p.rotation))
                        .position(x: p.x + p.width / 2, y: p.y + p.height / 2)
                }
                ZStack {
                    L5Card(radius: 26, fill: L5.deep, shadow: L5.light, depth: 6, highlighted: highlighted)
                    HStack(spacing: 13) {
                        L5Text(shelf.title, 25, color: .white)
                        Image(systemName: "cart")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
                .place(26, 0, 230, 68)
            }
            .frame(width: 282, height: 446)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressStyle())
        .helpHint(helpPresses, isTarget: isNext)
        .place(originX, 176, 282, 446)
        .accessibilityLabel("رف " + shelf.title)
    }

    private var board: some View {
        ZStack(alignment: .top) {
            RoundedRectangle(cornerRadius: 4).fill(L5.deep.opacity(0.35)).frame(height: 9).offset(y: 16)
            RoundedRectangle(cornerRadius: 5).fill(L5.mid).frame(height: 16)
        }
        .frame(width: 258, height: 25, alignment: .top)
    }
}

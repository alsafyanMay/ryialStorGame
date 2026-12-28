
import SwiftUI

struct CompareProduct: Identifiable {
    let id: Int
    let name: String
    let price: Int
    let imageName: String
}

struct PayMoreQuestion {
    let products: [CompareProduct]

    var correctAnswer: Int {
        products.min(by: { $0.price < $1.price })!.id
    }

    /// اسم المنتجين بدون ترتيب، نعرف منه إذا السؤال تكرر.
    var pair: String {
        products.map(\.imageName).sorted().joined(separator: "|")
    }
}

struct PayMoreModel {

    /// أول مرة: الأسئلة الأساسية. بعد ما يخلص المستوى: منتجات ثانية مع بعض، غير أسئلة آخر مرة.
    static func newGame() -> [PayMoreQuestion] {
        guard let last = RoundOrder.last(level: 3) else { return questions }

        var catalog: [CompareProduct] = []
        for product in questions.flatMap(\.products)
        where !catalog.contains(where: { $0.imageName == product.imageName }) {
            catalog.append(product)
        }

        // كل زوج ممكن، بشرط إن سعر واحد أقل من الثاني.
        var pairs: [PayMoreQuestion] = []
        for (index, first) in catalog.enumerated() {
            for second in catalog.dropFirst(index + 1) where first.price != second.price {
                let sides = [first, second].shuffled()
                pairs.append(PayMoreQuestion(products: sides.enumerated().map { side, product in
                    CompareProduct(id: side + 1, name: product.name, price: product.price, imageName: product.imageName)
                }))
            }
        }

        // المنتج ما يطلع أكثر من مرتين في اللعبة، ولا في سؤالين ورا بعض.
        for _ in 0..<300 {
            var game: [PayMoreQuestion] = []
            for question in pairs.shuffled() where !last.contains(question.pair) {
                let names = question.products.map(\.imageName)
                let used = game.flatMap(\.products).map(\.imageName)
                let previous = game.last?.products.map(\.imageName) ?? []
                guard names.allSatisfy({ name in
                    !previous.contains(name) && used.filter { $0 == name }.count < 2
                }) else { continue }
                game.append(question)
                if game.count == questions.count { return game }
            }
        }
        return questions.shuffled()
    }

    /// كل منتج له سعر واحد في كل الأسئلة، وقريب من سعره في البقالة.
    static let questions: [PayMoreQuestion] = [

        PayMoreQuestion(products: [
            CompareProduct(id: 1, name: "شاني", price: 3, imageName: "l5_shani"),
            CompareProduct(id: 2, name: "شيبس", price: 5, imageName: "l5_lays_mango")
        ]),

        PayMoreQuestion(products: [
            CompareProduct(id: 1, name: "كنزا", price: 2, imageName: "l5_kinza_cola"),
            CompareProduct(id: 2, name: "ماء", price: 1, imageName: "l5_nova_water")
        ]),

        PayMoreQuestion(products: [
            CompareProduct(id: 1, name: "كولا", price: 2, imageName: "l5_sun_cola"),
            CompareProduct(id: 2, name: "كيندر", price: 4, imageName: "l5_kinder_joy")
        ]),

        PayMoreQuestion(products: [
            CompareProduct(id: 1, name: "كرتون أوريو", price: 10, imageName: "l5_oreo"),
            CompareProduct(id: 2, name: "شاني", price: 3, imageName: "l5_shani")
        ]),

        PayMoreQuestion(products: [
            CompareProduct(id: 1, name: "شيبس", price: 5, imageName: "l5_lays_mango"),
            CompareProduct(id: 2, name: "كنزا", price: 2, imageName: "l5_kinza_cola")
        ])
    ]
}

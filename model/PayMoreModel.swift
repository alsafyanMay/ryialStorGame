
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
}

struct PayMoreModel {

    static let questions: [PayMoreQuestion] = [

        PayMoreQuestion(products: [
            CompareProduct(id: 1, name: "شاني", price: 3, imageName: "juiceImage"),
            CompareProduct(id: 2, name: "شيبس", price: 5, imageName: "chipsImage")
        ]),

        PayMoreQuestion(products: [
            CompareProduct(id: 1, name: "كنزا", price: 2, imageName: "kinzaImage"),
            CompareProduct(id: 2, name: "ماء", price: 1, imageName: "waterImage")
        ]),

        PayMoreQuestion(products: [
            CompareProduct(id: 1, name: "كولا", price: 4, imageName: "colaImage"),
            CompareProduct(id: 2, name: "كيندر", price: 5, imageName: "kinderImage")
        ]),

        PayMoreQuestion(products: [
            CompareProduct(id: 1, name: "أوريو", price: 3, imageName: "oreoImage"),
            CompareProduct(id: 2, name: "شاني", price: 5, imageName: "juiceImage")
        ]),

        PayMoreQuestion(products: [
            CompareProduct(id: 1, name: "شيبس", price: 5, imageName: "chipsImage"),
            CompareProduct(id: 2, name: "كنزا", price: 2, imageName: "kinzaImage")
        ])
    ]
}

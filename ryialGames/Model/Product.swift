import Foundation
import SwiftData

@Model
final class Product {
    @Attribute(.unique) var id: UUID
    var name: String
    var section: String
    var price: Double
    var image: String

    @Relationship(inverse: \Round.products)
    var rounds: [Round] = []

    init(id: UUID = UUID(), name: String, section: String, price: Double, image: String) {
        self.id = id
        self.name = name
        self.section = section
        self.price = price
        self.image = image
    }
}

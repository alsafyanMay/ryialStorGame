import Foundation
import SwiftData

extension ShopCatalog {
    /// المنتجات والفلوس من الداتا بيس. إذا كانت فاضية نستخدم `SeedData`.
    static var database: ShopCatalog {
        let context = AppDatabase.container.mainContext
        guard let products = try? context.fetch(FetchDescriptor<Product>()),
              let money = try? context.fetch(FetchDescriptor<Money>()) else { return .seed }
        let catalog = ShopCatalog(
            products: products.map { (name: $0.name, section: $0.section, price: $0.price, image: $0.image) },
            money: money.map { (value: $0.value, image: $0.image) })
        return catalog.isPlayable ? catalog : .seed
    }
}

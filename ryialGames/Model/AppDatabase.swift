import Foundation
import SwiftData

/// الداتا بيس المحلية حقت التطبيق كله، على الجهاز بس.
enum AppDatabase {
    static let container: ModelContainer = {
        let container: ModelContainer
        do {
            container = try makeContainer(inMemory: false)
        } catch {
            // لو ملف الداتا بيس قديم وما انفتح، نشتغل بدون حفظ بدل ما يطيح التطبيق.
            print("تعذّر فتح الداتا بيس: \(error)")
            container = try! makeContainer(inMemory: true)
        }
        do {
            try syncShop(container.mainContext)
        } catch {
            print("تعذّر تحديث المنتجات والفلوس: \(error)")
        }
        return container
    }()

    private static func makeContainer(inMemory: Bool) throws -> ModelContainer {
        try ModelContainer(
            for: Level.self, Round.self, Product.self, Money.self, Voice.self,
            Player.self, ParentProfile.self, Wallet.self, LevelTrack.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: inMemory))
    }

    /// يخلي المنتجات والفلوس زي `SeedData` بالضبط، فأي تعديل هناك يوصل مع التشغيل الجاي.
    private static func syncShop(_ context: ModelContext) throws {
        var products: [String: Product] = [:]
        for product in try context.fetch(FetchDescriptor<Product>()) {
            if products[product.name] == nil, SeedData.products.contains(where: { $0.0 == product.name }) {
                products[product.name] = product
            } else {
                context.delete(product)
            }
        }
        for (name, section, price, image) in SeedData.products {
            if let product = products[name] {
                product.section = section
                product.price = price
                product.image = image
            } else {
                context.insert(Product(name: name, section: section, price: price, image: image))
            }
        }

        let money = try context.fetch(FetchDescriptor<Money>())
        for (value, image) in SeedData.money {
            if let item = money.first(where: { $0.value == value }) {
                item.image = image
            } else {
                context.insert(Money(value: value, image: image))
            }
        }
        try context.save()
    }
}

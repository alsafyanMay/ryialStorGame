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
            try seedIfNeeded(container.mainContext)
            try syncTitles(container.mainContext)
            try syncShop(container.mainContext)
        } catch {
            print("تعذّر تحديث الداتا بيس: \(error)")
        }
        return container
    }()

    private static func makeContainer(inMemory: Bool) throws -> ModelContainer {
        try ModelContainer(
            for: Level.self, Round.self, Product.self, Money.self, Voice.self,
            Player.self, ParentProfile.self, Wallet.self, LevelTrack.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: inMemory))
    }

    /// أول تشغيل: نعبّي المستويات والراوندز وكل شي من `DataSeeder`.
    private static func seedIfNeeded(_ context: ModelContext) throws {
        guard try context.fetchCount(FetchDescriptor<Level>()) == 0 else { return }
        // نسخة أقدم كانت تحفظ المنتجات والفلوس بس، نشيلها عشان ما تتكرر.
        try context.fetch(FetchDescriptor<Product>()).forEach { context.delete($0) }
        try context.fetch(FetchDescriptor<Money>()).forEach { context.delete($0) }
        try DataSeeder.seed(context)
    }

    /// لو تغير اسم لعبة في `SeedData.levels` يتغير في التطبيق مع التشغيل الجاي.
    private static func syncTitles(_ context: ModelContext) throws {
        for level in try context.fetch(FetchDescriptor<Level>()) {
            let index = level.order - 1
            guard SeedData.levels.indices.contains(index), level.title != SeedData.levels[index] else { continue }
            level.title = SeedData.levels[index]
        }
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

extension Level {
    /// اسم اللعبة من الداتا بيس حسب رقم المستوى (من ١ إلى ٥).
    @MainActor static func title(order: Int) -> String {
        let descriptor = FetchDescriptor<Level>(predicate: #Predicate { $0.order == order })
        if let level = try? AppDatabase.container.mainContext.fetch(descriptor).first { return level.title }
        return SeedData.levels.indices.contains(order - 1) ? SeedData.levels[order - 1] : ""
    }
}

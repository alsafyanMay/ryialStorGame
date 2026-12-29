import Foundation
import SwiftData

enum DataSeeder {
    static func seed(_ context: ModelContext) throws {
        guard try context.fetchCount(FetchDescriptor<Level>()) == 0 else { return }

        var products: [String: Product] = [:]
        for (name, section, price, image) in SeedData.products {
            let product = Product(name: name, section: section, price: price, image: image)
            context.insert(product)
            products[name] = product
        }

        var money: [Double: Money] = [:]
        for (value, image) in SeedData.money {
            let item = Money(value: value, image: image)
            context.insert(item)
            money[value] = item
        }

        var levels: [Level] = []
        for (index, title) in SeedData.levels.enumerated() {
            let level = Level(title: title, order: index + 1, prompt: title)
            context.insert(level)
            levels.append(level)
        }

        for row in SeedData.rounds {
            let level = levels[row.level - 1]
            let round = Round(lvlId: level.id, number: row.number,
                              hint: row.hint, correctAnswer: row.answer)
            context.insert(round)
            round.level = level
            round.type = row.type
            round.question = row.question
            round.options = row.options
            round.itemCount = row.count
            round.instruction = row.instruction
            round.explanation = row.explanation
            round.products = row.products.map { products[$0]! }
            if let value = row.money { round.moneyId = money[value]?.id }
        }

        context.insert(ParentProfile(passcode: "1234"))
        try context.save()
    }

    /// يضيف الأصوات الناقصة، ويصحح اسم الملف إذا تغيّر، حتى لو باقي البيانات موجودة من قبل
    static func seedVoices(_ context: ModelContext) throws {
        let saved = try context.fetch(FetchDescriptor<Voice>())
        for voice in saved {
            guard let row = SeedData.voices.first(where: { $0.1 == voice.key }), row.3 != voice.audio else { continue }
            voice.audio = row.3
        }
        let existing = Set(saved.map(\.key))
        let levels = try context.fetch(FetchDescriptor<Level>())

        for (number, key, text, audio) in SeedData.voices where !existing.contains(key) {
            let level = levels.first { $0.order == number }
            let voice = Voice(levelId: level?.id, key: key, text: text, audio: audio)
            context.insert(voice)
            voice.level = level
        }
        try context.save()
    }
}

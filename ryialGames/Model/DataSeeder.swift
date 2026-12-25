import Foundation
import SwiftData

private struct SeedPayload: Decodable {
    struct MoneyDTO: Decodable { let value: Double; let image: String }
    struct ProductDTO: Decodable { let idKey: String; let name: String; let section: String; let price: Double; let image: String }
    struct RoundDTO: Decodable { let number: Int; let hint: String; let correctAnswer: String; let productKeys: [String] }
    struct LevelDTO: Decodable { let idKey: String; let title: String; let order: Int; let prompt: String; let rounds: [RoundDTO] }
    struct VoiceDTO: Decodable { let levelOrder: Int; let key: String; let text: String; let audio: String }

    let money: [MoneyDTO]
    let products: [ProductDTO]
    let levels: [LevelDTO]
    let voices: [VoiceDTO]
}

@MainActor
enum DataSeeder {
    static func seedIfNeeded(context: ModelContext) {
        do {
            // نتحقق من Levels أو Money؛ لو موجودة لا نكرر الزرع
            let existingLevels = try context.fetch(FetchDescriptor<Level>())
            guard existingLevels.isEmpty else { return }

            guard let url = Bundle.main.url(forResource: "seed_data", withExtension: "json") else {
                print("seed_data.json not found")
                return
            }

            let data = try Data(contentsOf: url)
            let payload = try JSONDecoder().decode(SeedPayload.self, from: data)

            // 1) Money (6)
            for m in payload.money {
                context.insert(Money(value: m.value, image: m.image))
            }

            // 2) Products (15) + ربط بمفتاح مؤقت للـ Rounds
            var productMap: [String: Product] = [:]
            for p in payload.products {
                let item = Product(name: p.name, section: p.section, price: p.price, image: p.image)
                context.insert(item)
                productMap[p.idKey] = item
            }

            // 3) Levels (6) + Rounds (5 لكل مرحلة = 30)
            var levelByOrder: [Int: Level] = [:]
            for l in payload.levels.sorted(by: { $0.order < $1.order }) {
                let level = Level(title: l.title, order: l.order, prompt: l.prompt)
                context.insert(level)
                levelByOrder[l.order] = level

                for r in l.rounds {
                    let round = Round(
                        lvlId: level.id,
                        number: r.number,
                        hint: r.hint,
                        correctAnswer: r.correctAnswer,
                        level: level
                    )
                    round.products = r.productKeys.compactMap { productMap[$0] }
                    context.insert(round)
                }
            }

            // 4) Voices (20)
            for v in payload.voices {
                let level = levelByOrder[v.levelOrder]
                let voice = Voice(
                    levelId: level?.id ?? UUID(),
                    key: v.key,
                    text: v.text,
                    audio: v.audio,
                    level: level
                )
                context.insert(voice)
            }

            try context.save()
        } catch {
            print("DataSeeder error: \(error.localizedDescription)")
        }
    }
}

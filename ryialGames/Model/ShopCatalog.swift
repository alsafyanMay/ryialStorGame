import Foundation

/// المنتجات والفلوس اللي نختار منها كل لعبة جديدة.
struct ShopCatalog {
    let items: [BasketGame.Item]
    let cash: [BasketGame.Cash]

    /// الفئات اللي نستخدمها في هالمستوى. الباقي في الداتا بيس للمستويات الثانية.
    private static let usedCash = [1, 5, 10]

    /// أي منتج قسمه مو من الرفوف الثلاثة، أو ما له سعر، ما يطلع.
    init(products: [(name: String, section: String, price: Double, image: String)],
         money: [(value: Double, image: String)]) {
        items = products.compactMap { product in
            guard let shelf = BasketGame.Shelf(rawValue: product.section), product.price > 0 else { return nil }
            return BasketGame.Item(name: product.name, shelf: shelf, price: product.price, image: product.image)
        }
        cash = money.compactMap { money in
            guard let value = Self.usedCash.first(where: { Double($0) == money.value }) else { return nil }
            return BasketGame.Cash(value: value, image: money.image)
        }
    }

    /// نفس بيانات `SeedData`، بدون داتا بيس.
    static var seed: ShopCatalog {
        ShopCatalog(products: SeedData.products.map { (name: $0.0, section: $0.1, price: $0.2, image: $0.3) },
                    money: SeedData.money.map { (value: $0.0, image: $0.1) })
    }

    /// نقدر نلعب إذا فيه رفّين على الأقل، وفيه ريال ندفع به.
    var isPlayable: Bool { Set(items.map(\.shelf)).count > 1 && cash.contains { $0.value == 1 } }

    /// لعبة جديدة: أغراض عشوائية حسب المرحلة، كل واحد من رف مختلف، غير أغراض اللعبة اللي قبل.
    func newGame(_ stage: BasketGame.Stage = .one, avoiding previous: [BasketGame.Item] = []) -> BasketGame {
        let shelves = BasketGame.Shelf.allCases.map { shelf in items.filter { $0.shelf == shelf } }
        // كل القوائم الممكنة: من كل رف ناخذ غرض أو نتركه.
        var lists: [[BasketGame.Item]] = [[]]
        for shelf in shelves {
            lists += lists.flatMap { list in shelf.map { list + [$0] } }
        }
        let count = min(stage.itemCount, shelves.filter { !$0.isEmpty }.count)
        lists = lists.filter { $0.count == count }

        // المجموع ريالات صحيحة بدون فاصلة، وينقدر يندفع بأربع قطع أو أقل.
        let good = lists.filter { list in
            let total = list.reduce(0) { $0 + $1.price }
            let riyals = Int(total)
            return total == Double(riyals) && riyals / 10 + riyals % 10 / 5 + riyals % 5 <= 4
        }
        let fresh = good.filter { list in !list.contains(where: previous.contains) }
        let list = fresh.randomElement() ?? good.randomElement() ?? lists.randomElement() ?? []
        return BasketGame(stage: stage, lines: list.shuffled().map { line(for: $0) }, cash: cash)
    }

    /// المنتج الصح ومعه واحد ثاني من نفس الرف. ما نحط شيبس مع شيبس عشان ما تتلخبط البنت.
    private func line(for item: BasketGame.Item) -> BasketGame.Line {
        let others = items.filter { $0.shelf == item.shelf && $0 != item }
        let other = others.filter { Self.kind($0) != Self.kind(item) }.randomElement() ?? others.randomElement()
        return BasketGame.Line(item: item, options: ([item] + (other.map { [$0] } ?? [])).shuffled())
    }

    /// نوع المنتج من اسم صورته: l5_lays_mango ← lays.
    private static func kind(_ item: BasketGame.Item) -> String {
        let parts = item.image.split(separator: "_")
        return String(parts.count > 1 ? parts[1] : parts.first ?? "")
    }
}

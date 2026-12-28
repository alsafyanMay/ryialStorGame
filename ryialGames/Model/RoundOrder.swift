//
//  RoundOrder.swift
//  ryialGames
//
//  يغيّر ترتيب الراوندز كل ما انلعب المستوى مرة ثانية، عشان ما ينحفظ الترتيب.
//

import Foundation

enum RoundOrder {

    /// أول مرة: الترتيب الأصلي من السهل للصعب.
    /// بعد ما يخلص المستوى: ترتيب جديد، ولا راوند يجي في نفس مكانه آخر مرة.
    static func next<Item>(_ items: [Item], level: Int, id: (Item) -> Int) -> [Item] {
        guard let last = last(level: level) else { return items }
        for _ in 0..<300 {
            let order = items.shuffled()
            let ids = order.map(id).map(String.init)
            let isMoved = zip(ids, last).allSatisfy { $0 != $1 }
            let hasTwins = zip(ids, ids.dropFirst()).contains { $0 == $1 }
            if isMoved && !hasTwins { return order }
        }
        return items.shuffled()
    }

    /// آخر ترتيب انلعب للآخر، أو nil إذا المستوى ما خلص ولا مرة.
    static func last(level: Int) -> [String]? {
        UserDefaults.standard.stringArray(forKey: key(level))
    }

    /// تناديها اللعبة لما تخلص كل الراوندز.
    static func save(_ ids: [String], level: Int) {
        UserDefaults.standard.set(ids, forKey: key(level))
    }

    /// مع «نبدأ من جديد» يرجع الترتيب الأصلي.
    static func reset() {
        for level in 1...5 { UserDefaults.standard.removeObject(forKey: key(level)) }
    }

    private static func key(_ level: Int) -> String { "roundOrder_\(level)" }
}

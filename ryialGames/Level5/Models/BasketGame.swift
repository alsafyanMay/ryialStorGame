import Foundation

/// قواعد المستوى ٥ (السلة والكاشير). ما فيه أي شي من الواجهة هنا، عشان ينفع يتجرّب لحاله.
nonisolated struct BasketGame: Codable, Equatable {

    nonisolated enum Shelf: String, Codable, CaseIterable { case sweets, bread, fridge }

    nonisolated enum Item: String, Codable, CaseIterable {
        case chips, water
        /// الرف اللي نلقى فيه الغرض.
        var shelf: Shelf { self == .chips ? .sweets : .fridge }
    }

    nonisolated enum ChipsSize: String, Codable, CaseIterable {
        case large, small
        var price: Int { self == .large ? 5 : 2 }
    }

    nonisolated enum Drink: String, Codable, CaseIterable {
        case water, shani
        var price: Int { self == .water ? 2 : 3 }
    }

    nonisolated enum Money: Int, Codable, CaseIterable { case five = 5, one = 1 }

    nonisolated enum Phase: String, Codable { case shopping, cashier, bag, reward }

    nonisolated enum Popup: Codable, Equatable {
        case chooseChips
        case chooseDrink
        case wrongShelf(Item)
        case wrongDrink
        case wrongMoney(Money)

        var isRetry: Bool { self != .chooseChips && self != .chooseDrink }
    }

    private(set) var phase: Phase = .shopping
    private(set) var popup: Popup?
    private(set) var chips: ChipsSize?
    private(set) var hasWater = false
    /// الغرض اللي نعطي تلميح عن رفّه بعد الغلط.
    private(set) var hintFor: Item?
    /// عدد الأوراق والعملات اللي اندفعت من `paymentPlan`.
    private(set) var paidCount = 0
    private(set) var mistakes = 0

    init() {}

    // MARK: قيم محسوبة

    /// الغرض الجاي من القائمة، أو nil إذا كملت.
    var nextItem: Item? {
        if chips == nil { return .chips }
        return hasWater ? nil : .water
    }

    var isListComplete: Bool { nextItem == nil }

    var total: Int { (chips?.price ?? 0) + (hasWater ? Drink.water.price : 0) }

    /// الأوراق والعملات اللي يطلبها الكاشير بالترتيب: الخمسات أول، بعدها الريالات.
    var paymentPlan: [Money] {
        Array(repeating: .five, count: total / 5) + Array(repeating: .one, count: total % 5)
    }

    /// المبلغ اللي يطلبه الكاشير الحين، أو nil إذا دفعنا كل المبلغ.
    var requestedMoney: Money? { paidCount < paymentPlan.count ? paymentPlan[paidCount] : nil }

    var isFullyPaid: Bool { phase != .shopping && requestedMoney == nil }

    func has(_ item: Item) -> Bool { item == .chips ? chips != nil : hasWater }

    // MARK: التسوق

    mutating func tapShelf(_ shelf: Shelf) {
        guard phase == .shopping, popup == nil, let item = nextItem else { return }
        if shelf == item.shelf {
            popup = item == .chips ? .chooseChips : .chooseDrink
        } else {
            mistakes += 1
            popup = .wrongShelf(item)
        }
    }

    mutating func choose(_ size: ChipsSize) {
        guard popup == .chooseChips else { return }
        chips = size
        hintFor = nil
        popup = nil
    }

    mutating func choose(_ drink: Drink) {
        guard popup == .chooseDrink else { return }
        switch drink {
        case .water:
            hasWater = true
            hintFor = nil
            popup = nil
        case .shani:
            mistakes += 1
            popup = .wrongDrink
        }
    }

    /// زر الإغلاق (✕) في نافذة الاختيار، أو زر «نجرب» بعد الغلط.
    mutating func dismissPopup() {
        switch popup {
        case .wrongShelf(let item): hintFor = item
        case .wrongDrink: hintFor = .water
        default: break
        }
        popup = nil
    }

    // MARK: الكاشير

    mutating func goToCashier() {
        guard phase == .shopping, popup == nil, isListComplete else { return }
        phase = .cashier
        paidCount = 0
    }

    mutating func pay(_ money: Money) {
        guard phase == .cashier, popup == nil, let wanted = requestedMoney else { return }
        if money == wanted {
            paidCount += 1
        } else {
            mistakes += 1
            popup = .wrongMoney(wanted)
        }
    }

    mutating func takeBag() {
        guard phase == .cashier, isFullyPaid else { return }
        phase = .bag
    }

    mutating func finish() {
        guard phase == .bag else { return }
        phase = .reward
    }

    /// زر «رجوع». يرجّع true إذا المفروض نطلع من المستوى كله.
    mutating func goBack() -> Bool {
        if popup != nil { dismissPopup(); return false }
        guard phase == .cashier, !isFullyPaid else { return true }
        phase = .shopping
        paidCount = 0
        return false
    }
}

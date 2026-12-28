import Foundation

/// قواعد المستوى ٥ (السلة والكاشير). ما فيه أي شي من الواجهة هنا، عشان ينفع يتجرّب لحاله.
nonisolated struct BasketGame: Codable, Equatable {

    /// مراحل اللعبة: كل مرحلة فيها غرض زيادة.
    nonisolated enum Stage: Int, Codable, CaseIterable {
        case one = 1, two, three
        /// كم غرض في قائمة «نشتري».
        var itemCount: Int { rawValue }
        /// المرحلة الجاية، أو nil إذا هذي الأخيرة.
        var next: Stage? { Stage(rawValue: rawValue + 1) }
    }

    /// القيمة هي نفسها `section` في `Product`.
    nonisolated enum Shelf: String, Codable, CaseIterable {
        case sweets = "الحلويات", bread = "الخبز", fridge = "الثلاجة"
    }

    /// منتج من الداتا بيس.
    nonisolated struct Item: Codable, Hashable {
        let name: String
        let shelf: Shelf
        let price: Double
        let image: String
    }

    /// غرض في قائمة «نشتري»، ومعه الخيارات اللي تطلع لما نفتح رفّه (الصح من ضمنها).
    nonisolated struct Line: Codable, Equatable {
        let item: Item
        let options: [Item]
    }

    /// ورقة أو عملة من الداتا بيس.
    nonisolated struct Cash: Codable, Hashable {
        let value: Int
        let image: String
    }

    nonisolated enum Phase: String, Codable { case shopping, cashier, bag, reward }

    nonisolated enum Popup: Codable, Equatable {
        case choose(Line)
        case wrongShelf(Item)
        case wrongItem(picked: Item, wanted: Item)
        case wrongMoney(Cash)
    }

    let stage: Stage
    let lines: [Line]
    /// الفلوس اللي تقدر تدفع فيها، من الأكبر للأصغر. لازم يكون فيها ريال.
    let cash: [Cash]

    private(set) var phase: Phase = .shopping
    private(set) var popup: Popup?
    /// كم غرض من القائمة صار في السلة.
    private(set) var collectedCount = 0
    /// الغرض اللي نعطي تلميح عن رفّه بعد الغلط.
    private(set) var hintFor: Item?
    /// عدد الأوراق والعملات اللي اندفعت من `paymentPlan`.
    private(set) var paidCount = 0
    private(set) var mistakes = 0

    init(stage: Stage, lines: [Line], cash: [Cash]) {
        self.stage = stage
        self.lines = lines
        self.cash = cash.sorted { $0.value > $1.value }
    }

    // MARK: قيم محسوبة

    var items: [Item] { lines.map(\.item) }

    /// الغرض الجاي من القائمة، أو nil إذا كملت.
    var nextItem: Item? { collectedCount < lines.count ? lines[collectedCount].item : nil }

    var isListComplete: Bool { nextItem == nil }

    /// مجموع الأغراض اللي في السلة، وممكن يكون فيه نص ريال.
    var total: Double { items.prefix(collectedCount).reduce(0) { $0 + $1.price } }

    /// الريالات الصحيحة من المجموع: ٥٫٥ ← ٥.
    var wholeRiyals: Int { Int(total) }

    /// استراتيجية «ريال زيادة»: إذا المجموع فيه نص، نزيد ريال.
    var needsExtraRiyal: Bool { total > Double(wholeRiyals) }

    /// اللي تدفعه البنت: ٥٫٥ ← ٦.
    var amountToPay: Int { wholeRiyals + (needsExtraRiyal ? 1 : 0) }

    /// اللي يطلبه الكاشير بالترتيب: الريالات الصحيحة من الأكبر للأصغر، وآخر شي الريال الزيادة.
    var paymentPlan: [Cash] {
        var plan: [Cash] = []
        var left = wholeRiyals
        for money in cash {
            while money.value > 0, left >= money.value {
                plan.append(money)
                left -= money.value
            }
        }
        if needsExtraRiyal, let riyal = cash.last { plan.append(riyal) }
        return plan
    }

    /// المبلغ اللي يطلبه الكاشير الحين، أو nil إذا دفعنا كل المبلغ.
    var requestedMoney: Cash? { paidCount < paymentPlan.count ? paymentPlan[paidCount] : nil }

    /// وصلنا للريال الزيادة؟
    var isAtExtraRiyal: Bool { needsExtraRiyal && paidCount == paymentPlan.count - 1 }

    var isFullyPaid: Bool { phase != .shopping && requestedMoney == nil }

    // MARK: التسوق

    mutating func tapShelf(_ shelf: Shelf) {
        guard phase == .shopping, popup == nil, let item = nextItem else { return }
        if shelf == item.shelf {
            popup = .choose(lines[collectedCount])
        } else {
            mistakes += 1
            popup = .wrongShelf(item)
        }
    }

    mutating func choose(_ picked: Item) {
        guard case .choose(let line) = popup else { return }
        if picked == line.item {
            collectedCount += 1
            hintFor = nil
            popup = nil
        } else {
            mistakes += 1
            popup = .wrongItem(picked: picked, wanted: line.item)
        }
    }

    /// زر الإغلاق (✕) في نافذة الاختيار، أو زر «نجرب» بعد الغلط.
    mutating func dismissPopup() {
        switch popup {
        case .wrongShelf(let item): hintFor = item
        case .wrongItem(_, let wanted): hintFor = wanted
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

    mutating func pay(_ money: Cash) {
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

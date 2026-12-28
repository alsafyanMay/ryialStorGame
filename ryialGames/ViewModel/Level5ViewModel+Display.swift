import Foundation

/// سطر في قائمة «نشتري».
struct ShoppingRow: Identifiable {
    let id: Int
    let item: BasketGame.Item
    let isDone: Bool

    var name: String { item.name }
    var imageName: String { item.image }
    var accessibilityText: String { name + (isDone ? "، في السلة" : "، باقي") }
}

/// خانة دفع عند الكاشير.
struct PaymentSlot: Identifiable {
    enum State { case paid, current, waiting }

    let id: Int
    let money: BasketGame.Cash
    let state: State
    /// خانة «ريال زيادة».
    let isExtra: Bool

    var accessibilityText: String {
        (isExtra ? "ريال زيادة" : money.title) + (state == .paid ? "، مدفوع" : "، باقي")
    }
}

/// كل شي تعرضه الشاشات، جاهز. الـViews ما تحسب ولا تقرر شي.
extension Level5ViewModel {

    // MARK: عام

    var phase: BasketGame.Phase { game.phase }
    var popup: BasketGame.Popup? { game.popup }
    var title: String {
        if showsHelp { return "لولو تعلّمنا" }
        // اسم اللعبة من الداتا بيس
        return game.phase == .shopping ? Level.title(order: 5) : "عند الكاشير"
    }
    var totalText: String { BasketTexts.price(game.total) + " ريال" }
    var stage: BasketGame.Stage { game.stage }
    /// زر صفحة الكيس: «المرحلة ٢»، وفي آخر مرحلة «التالي».
    var nextTitle: String { game.stage.next.map(BasketTexts.name) ?? "التالي" }
    /// صور الأغراض اللي اشتريناها، بترتيب القائمة.
    var itemImages: [String] { game.items.map(\.image) }

    // MARK: البقالة

    var shoppingRows: [ShoppingRow] {
        game.items.enumerated().map { ShoppingRow(id: $0.offset, item: $0.element, isDone: $0.offset < game.collectedCount) }
    }
    var shoppingPrompt: String { BasketTexts.shoppingPrompt(game) }
    var isListComplete: Bool { game.isListComplete }

    /// الرف اللي يتلوّن بالذهبي بعد الغلط.
    func isHighlighted(_ shelf: BasketGame.Shelf) -> Bool { game.hintFor?.shelf == shelf }

    /// الرف اللي فيه الغرض اللي عليه الدور.
    func isNext(_ shelf: BasketGame.Shelf) -> Bool { game.nextItem?.shelf == shelf }

    // MARK: الكاشير

    var cashierPrompt: String { BasketTexts.cashierPrompt(game) }
    var isFullyPaid: Bool { game.isFullyPaid }
    var paidText: String { "دفعنا " + BasketTexts.riyal(game.amountToPay) }
    var cash: [BasketGame.Cash] { game.cash }

    var paymentSlots: [PaymentSlot] {
        let plan = game.paymentPlan
        return plan.enumerated().map { index, money in
            PaymentSlot(id: index, money: money,
                        state: index < game.paidCount ? .paid : (index == game.paidCount ? .current : .waiting),
                        isExtra: game.needsExtraRiyal && index == plan.count - 1)
        }
    }

    func isRequested(_ money: BasketGame.Cash) -> Bool { game.requestedMoney == money }

    // MARK: النوافذ

    var popupTitle: String { popup.map(BasketTexts.popupTitle) ?? "" }
    var popupDetail: String { popup.map(BasketTexts.popupDetail) ?? "" }

    /// صورة نافذة «نجرب مرة ثانية».
    var retryImageName: String {
        switch popup {
        case .wrongShelf(let item): return item.image
        case .wrongItem(_, let wanted): return wanted.image
        case .wrongMoney(let money): return money.image
        default: return ""
        }
    }
}

// MARK: - النصوص

extension BasketGame.Cash {
    var title: String { BasketTexts.riyal(value) }
    var isNote: Bool { value >= 5 }
}

extension BasketGame.Shelf {
    var title: String { rawValue }
}

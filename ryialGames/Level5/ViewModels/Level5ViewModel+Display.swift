import Foundation

/// سطر في قائمة «نشتري».
struct ShoppingRow: Identifiable {
    let item: BasketGame.Item
    let isDone: Bool

    var id: BasketGame.Item { item }
    var name: String { BasketTexts.name(item) }
    var imageName: String { item.imageName }
    var accessibilityText: String { name + (isDone ? "، في السلة" : "، باقي") }
}

/// خانة دفع عند الكاشير.
struct PaymentSlot: Identifiable {
    enum State { case paid, current, waiting }

    let id: Int
    let money: BasketGame.Money
    let state: State

    var accessibilityText: String { money.title + (state == .paid ? "، مدفوع" : "، باقي") }
}

/// كل شي تعرضه الشاشات، جاهز. الـViews ما تحسب ولا تقرر شي.
extension Level5ViewModel {

    // MARK: عام

    var phase: BasketGame.Phase { game.phase }
    var popup: BasketGame.Popup? { game.popup }
    var title: String { showsHelp ? "لولو تعلّمنا" : BasketTexts.title(game.phase) }
    var totalText: String { BasketTexts.riyal(game.total) }

    // MARK: البقالة

    var shoppingRows: [ShoppingRow] {
        BasketGame.Item.allCases.map { ShoppingRow(item: $0, isDone: game.has($0)) }
    }
    var shoppingPrompt: String { BasketTexts.shoppingPrompt(game) }
    var isListComplete: Bool { game.isListComplete }

    /// الرف اللي يتلوّن بالذهبي بعد الغلط.
    func isHighlighted(_ shelf: BasketGame.Shelf) -> Bool { game.hintFor?.shelf == shelf }

    // MARK: الكاشير

    var cashierPrompt: String { BasketTexts.cashierPrompt(game) }
    var isFullyPaid: Bool { game.isFullyPaid }
    var paidText: String { "دفعنا " + totalText }

    var paymentSlots: [PaymentSlot] {
        game.paymentPlan.enumerated().map { index, money in
            PaymentSlot(id: index, money: money,
                        state: index < game.paidCount ? .paid : (index == game.paidCount ? .current : .waiting))
        }
    }

    func isRequested(_ money: BasketGame.Money) -> Bool { game.requestedMoney == money }

    // MARK: النوافذ

    var popupTitle: String { popup.map(BasketTexts.popupTitle) ?? "" }
    var popupDetail: String { popup.map(BasketTexts.popupDetail) ?? "" }

    /// صورة نافذة «نجرب مرة ثانية».
    var retryImageName: String {
        switch popup {
        case .wrongShelf(let item): return item.imageName
        case .wrongMoney(let money): return money.imageName
        default: return BasketGame.Item.water.imageName
        }
    }
}

// MARK: - أسماء الصور والنصوص

extension BasketGame.Item {
    var imageName: String { self == .chips ? "lays_mango" : "nova_water" }
}

extension BasketGame.ChipsSize {
    var title: String { self == .large ? "كبير" : "صغير" }
    var imageName: String { "lays_mango" }
}

extension BasketGame.Drink {
    var title: String { self == .water ? "مويه" : "شاني" }
    var imageName: String { self == .water ? "nova_water" : "shani" }
}

extension BasketGame.Money {
    var title: String { BasketTexts.riyal(rawValue) }
    var imageName: String { self == .five ? "note_5" : "coin_1" }
}

extension BasketGame.Shelf {
    var title: String { BasketTexts.name(self) }
}

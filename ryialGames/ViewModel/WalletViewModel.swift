//
//  WalletViewModel.swift
//  ryialGames
//
//  Created by Massah Abdulaziz Katzah on 17/07/1448 AH.
//

import Foundation
import Observation

enum WalletStep {
    case wallet
    case priceEntry
    case result
}

@Observable
class WalletViewModel {
    var currentStep: WalletStep = .wallet
    var navigationPath: [WalletStep] = []

    // القيم الابتدائية مطابقة للتصميم (٢×١٠ + ٣×٥ + ٥×١ = ٤٠ ريال)
    var counts: [MoneyDenomination: Int] = [
        .ten: 0,
        .five: 0,
        .one: 0
    ]

    var showAddMoneyModal: Bool = false
    var lastAdded: MoneyDenomination? = nil
    var priceText: String = ""
    /// رسالة «ما تكفي» فوق صفحة السعر.
    var showNotEnough: Bool = false

    // MARK: - بيانات المحفظة
    var totalBalance: Int {
        MoneyDenomination.allCases.reduce(0) { sum, denom in
            sum + (counts[denom, default: 0] * denom.rawValue)
        }
    }
    // مفاتيح الحفظ الدائم في الجهاز
        private static let countsKey = "wallet_counts"
        /// المبلغ اللي كان يعبّي المحفظة عليه. إذا تغيّر أو توّه اشتغل الزر، تتصفر المحفظة.
        private static let childLimitKey = "wallet_child_limit"

        /// «كم ريال نحط في المحفظة؟» من صفحة الأهل. المحفظة ما تزيد عنه أبدًا.
        let parentLimit: Int
        /// زر «تعديل المصروف بنفسه» من صفحة الأهل. إذا مطفي ما يقدر يضيف فلوس.
        let childCanAdd: Bool

        init() {
            let defaults = UserDefaults.standard
            parentLimit = min(max(0, defaults.object(forKey: "balance") as? Int ?? 20), 9999)
            childCanAdd = defaults.bool(forKey: "childCanEdit")

            guard childCanAdd else {
                // مطفي: مبلغ الأهل جاهز في المحفظة.
                counts = Self.mixedCounts(for: parentLimit)
                defaults.removeObject(forKey: Self.childLimitKey)
                return
            }
            if defaults.object(forKey: Self.childLimitKey) as? Int == parentLimit {
                // شغال: اللي أضافه بنفسه.
                counts = Self.loadCounts()
            } else {
                // توّه اشتغل أو الأهل غيّروا المبلغ: يبدأ من صفر ويعبّيها لين مبلغ الأهل.
                counts = Self.mixedCounts(for: 0)
                defaults.set(parentLimit, forKey: Self.childLimitKey)
            }
            saveCounts()
        }

        /// مع «نبدأ من جديد»: تتصفر المحفظة ويعبّيها من أول.
        static func reset() {
            UserDefaults.standard.removeObject(forKey: childLimitKey)
        }

        /// يوزّع المبلغ على ١٠ و٥ و١ عشان يكون معه فكّة. مثال: ٤٠ = ٢×١٠ و٣×٥ و٥×١.
        static func mixedCounts(for amount: Int) -> [MoneyDenomination: Int] {
            let ones = amount < 10 ? amount : 5 + amount % 5
            let pairs = (amount - ones) / 5
            let fives = min(pairs, pairs.isMultiple(of: 2) ? 2 : 3)
            return [.ten: (pairs - fives) / 2, .five: fives, .one: ones]
        }

        /// يقدر يضيف فلوس الحين؟
        var canAddMoney: Bool {
            childCanAdd && !isAtLimit
        }

        // MARK: - الحفظ والاسترجاع (UserDefaults)
        private func saveCounts() {
            let rawCounts = Dictionary(
                uniqueKeysWithValues: counts.map { (String($0.key.rawValue), $0.value) }
            )
            UserDefaults.standard.set(rawCounts, forKey: Self.countsKey)
        }

        private static func loadCounts() -> [MoneyDenomination: Int] {
            let saved = UserDefaults.standard.dictionary(forKey: countsKey) as? [String: Int] ?? [:]
            var result: [MoneyDenomination: Int] = [:]
            for denom in MoneyDenomination.allCases {
                result[denom] = max(0, saved[String(denom.rawValue)] ?? 0)
            }
            return result
        }
        var remainingToAdd: Int {
            max(0, parentLimit - totalBalance)
        }

        var isAtLimit: Bool {
            totalBalance >= parentLimit
        }

        func canAdd(_ denom: MoneyDenomination) -> Bool {
            totalBalance + denom.rawValue <= parentLimit
        }

    var isEmpty: Bool {
        totalBalance == 0
    }

    func count(for denom: MoneyDenomination) -> Int {
        counts[denom, default: 0]
    }

    var walletNotes: [MoneyDenomination] {
        flatten(counts)
    }

    var walletPromptText: String {
        if isEmpty { return "المحفظة فاضية" }
        if let lastAdded { return lastAdded.addedMessage }
        return "هذي فلوسنا في المحفظة"
    }

    func addMoney(_ denom: MoneyDenomination) {
            guard childCanAdd, canAdd(denom) else { return }

            counts[denom, default: 0] += 1
            lastAdded = denom
        saveCounts()
            if isAtLimit {
                showAddMoneyModal = false
            }
        }

    // MARK: - إدخال السعر
    var enteredPrice: Int {
        Int(priceText) ?? 0
    }

    var canCheckPrice: Bool {
        enteredPrice > 0
    }

    var priceDisplayText: String {
        priceText.isEmpty ? "" : toArabicDigits(priceText)
    }

    var pricePromptText: String {
        enteredPrice > 0 ? "نشوف هل تكفي" : "كم السعر؟"
    }

    // MARK: - صفحة النتيجة

    /// زر «هل تكفي؟»: إذا تكفي نروح لصفحة الباقي، وإذا ما تكفي تطلع رسالة بس.
    func showResult() {
        guard canCheckPrice, navigationPath.last != .result else { return }
        if isAffordable {
            navigationPath.append(.result)
        } else {
            showNotEnough = true
        }
    }

    func makeResult() -> WalletResult {
        let plan = paymentPlan(for: enteredPrice)
        return WalletResult(price: enteredPrice, balance: totalBalance,
                            paid: plan.paid, remaining: plan.remaining)
    }

    /// زر «رجوع»: نرجع للسعر اللي كتبناه.
    func backToPrice() {
        if navigationPath.last == .result { navigationPath.removeLast() }
    }

    /// زر «نختار شي أرخص»: نكتب سعر جديد.
    func chooseCheaper() {
        priceText = ""
        showNotEnough = false
    }

    /// زر «تمام».
    func backToWallet() {
        navigationPath = []
    }

    /// زر «أضف فلوس»: نرجع للمحفظة ونفتح نافذة الإضافة.
    func addMoreMoney() {
        showNotEnough = false
        navigationPath = []
        showAddMoneyModal = canAddMoney
    }

    static func preview(price: Int) -> WalletViewModel {
        let viewModel = WalletViewModel()
        viewModel.counts = [.ten: 2, .five: 3, .one: 5]
        viewModel.priceText = "\(price)"
        return viewModel
    }

    func appendDigit(_ digit: Int) {
        guard (0...9).contains(digit) else { return }
        if priceText.isEmpty && digit == 0 { return }
        guard priceText.count < 4 else { return }
        priceText.append("\(digit)")
    }

    func deleteLastDigit() {
        guard !priceText.isEmpty else { return }
        priceText.removeLast()
    }

    // MARK: - حساب النتيجة (تكفي / ما تكفي)
    var isAffordable: Bool {
        enteredPrice > 0 && enteredPrice <= totalBalance
    }

    var missingAmount: Int {
        max(0, enteredPrice - totalBalance)
    }

    var remainingAfterPurchase: Int {
        max(0, totalBalance - enteredPrice)
    }

    var missingNotes: [MoneyDenomination] {
        breakdown(amount: missingAmount)
    }

    // يحسب الفئات المدفوعة والباقية بناءً على الموجود فعلياً في المحفظة
    func paymentPlan(for price: Int) -> (paid: [MoneyDenomination], remaining: [MoneyDenomination]) {
        guard price > 0, price <= totalBalance else {
            return ([], flatten(counts))
        }

        var leftToPay = price
        var walletCopy = counts
        var paid: [MoneyDenomination] = []

        for denom in MoneyDenomination.allCases {
            let available = walletCopy[denom, default: 0]
            let needed = leftToPay / denom.rawValue
            let use = min(available, needed)
            if use > 0 {
                walletCopy[denom] = available - use
                leftToPay -= use * denom.rawValue
                paid.append(contentsOf: Array(repeating: denom, count: use))
            }
        }

        // إذا ما انضبط السعر بالضبط (مثل ١٥ من ورقتين ١٠)، ندفع أقل مبلغ أكبر من السعر، والباقي يرجع لنا فكّة
        if leftToPay > 0 {
            return (closestPayment(over: price), breakdown(amount: totalBalance - price))
        }

        return (paid, flatten(walletCopy))
    }

    /// أقل مبلغ فوق السعر من الموجود في المحفظة، وبأقل عدد قطع.
    private func closestPayment(over price: Int) -> [MoneyDenomination] {
        var best: (total: Int, pieces: [MoneyDenomination])?
        for tens in 0...count(for: .ten) {
            for fives in 0...count(for: .five) {
                for ones in 0...count(for: .one) {
                    let total = tens * 10 + fives * 5 + ones
                    let size = tens + fives + ones
                    guard total >= price else { continue }
                    if let best, (best.total, best.pieces.count) <= (total, size) { continue }
                    best = (total, flatten([.ten: tens, .five: fives, .one: ones]))
                }
            }
        }
        return best?.pieces ?? []
    }

    // MARK: - التنقّل
    func goToPriceEntry() {
        guard !isEmpty else { return }
        lastAdded = nil
        priceText = ""
        currentStep = .priceEntry
    }

    func checkPrice() {
        guard canCheckPrice else { return }
        currentStep = .result
    }

    func confirmPurchase() {
        guard isAffordable else { return }
        let plan = paymentPlan(for: enteredPrice)
        var updated: [MoneyDenomination: Int] = [.ten: 0, .five: 0, .one: 0]
        for denom in plan.remaining {
            updated[denom, default: 0] += 1
        }
        counts = updated
        priceText = ""
        lastAdded = nil
        currentStep = .wallet
    }

    func chooseCheaperItem() {
        priceText = ""
        currentStep = .priceEntry
    }

    func goBack() {
        switch currentStep {
        case .wallet:
            break
        case .priceEntry:
            currentStep = .wallet
        case .result:
            currentStep = .priceEntry
        }
    }

    // MARK: - أدوات مساعدة
    func breakdown(amount: Int) -> [MoneyDenomination] {
        var left = max(0, amount)
        var result: [MoneyDenomination] = []
        for denom in MoneyDenomination.allCases {
            let count = left / denom.rawValue
            if count > 0 {
                result.append(contentsOf: Array(repeating: denom, count: count))
                left -= count * denom.rawValue
            }
        }
        return result
    }

    private func flatten(_ dict: [MoneyDenomination: Int]) -> [MoneyDenomination] {
        var result: [MoneyDenomination] = []
        for denom in MoneyDenomination.allCases {
            let count = dict[denom, default: 0]
            if count > 0 {
                result.append(contentsOf: Array(repeating: denom, count: count))
            }
        }
        return result
    }

    func toArabicDigits(_ value: Int) -> String {
        toArabicDigits("\(value)")
    }

    func toArabicDigits(_ text: String) -> String {
        let map: [Character: Character] = [
            "0": "٠", "1": "١", "2": "٢", "3": "٣", "4": "٤",
            "5": "٥", "6": "٦", "7": "٧", "8": "٨", "9": "٩"
        ]
        return String(text.map { map[$0] ?? $0 })
    }
}

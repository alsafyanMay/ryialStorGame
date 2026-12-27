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
enum PriceCheckResult {
    case none
    case enough
    case notEnough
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
    var priceCheckResult: PriceCheckResult = .none

    // MARK: - بيانات المحفظة
    var totalBalance: Int {
        MoneyDenomination.allCases.reduce(0) { sum, denom in
            sum + (counts[denom, default: 0] * denom.rawValue)
        }
    }
    // مفاتيح الحفظ الدائم في الجهاز
        private static let parentLimitKey = "wallet_parent_limit"
        private static let countsKey = "wallet_counts"

        var parentLimit: Int = 40

        init() {
            
            let savedLimit = UserDefaults.standard.object(forKey: Self.parentLimitKey) as? Int
            self.parentLimit = savedLimit ?? 40
            self.counts = Self.loadCounts()
        }

        // MARK: - الحفظ والاسترجاع (UserDefaults)
        private func saveParentLimit() {
            UserDefaults.standard.set(parentLimit, forKey: Self.parentLimitKey)
        }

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

    func updateParentLimit(_ newLimit: Int) {
        parentLimit = max(0, newLimit)
        saveParentLimit()

        if totalBalance > parentLimit {
            counts = [.ten: 0, .five: 0, .one: 0]
            lastAdded = nil
            saveCounts()
        }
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
            guard canAdd(denom) else { return }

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
    func evaluateAffordability() {
        guard canCheckPrice else { return }
        priceCheckResult = enteredPrice <= totalBalance ? .enough : .notEnough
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

        // إذا ما انضبط السعر بالفئات الحالية بالضبط (مثل ١٥ من ورقتين ١٠)، يكمل بأصغر فئة متوفرة ويحسب الباقي فكّة
        if leftToPay > 0 {
            for denom in MoneyDenomination.allCases.reversed() {
                while leftToPay > 0 && walletCopy[denom, default: 0] > 0 {
                    walletCopy[denom, default: 0] -= 1
                    leftToPay -= denom.rawValue
                    paid.append(denom)
                }
                if leftToPay <= 0 { break }
            }
            return (paid, breakdown(amount: totalBalance - price))
        }

        return (paid, flatten(walletCopy))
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

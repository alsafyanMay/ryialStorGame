import Foundation
import Observation

enum LevelState {
    case locked, current, done
}

@Observable
class ViewModel {
    var showSettings = false
    var stars = 15

    var currentOrder = max(UserDefaults.standard.integer(forKey: "currentOrder"), 1)
    

    var selectedOrder = min(max(UserDefaults.standard.integer(forKey: "currentOrder"), 1), 5)

    let images = ["level1", "level2", "level3", "level4", "level5"]

    func select(_ order: Int) {
        selectedOrder = order
    }

    func shortTitle(_ title: String) -> String {
        String(title.split(separator: ".").last ?? "").trimmingCharacters(in: .whitespaces)
    }

    func state(of order: Int) -> LevelState {
        if order < currentOrder {
            return .done
        } else if order == currentOrder {
            return .current
        } else {
            return .locked
        }
    }

    func complete(_ order: Int) {
        guard state(of: order) == .current else { return }
        currentOrder += 1
        selectedOrder = min(currentOrder, icons.count)
        UserDefaults.standard.set(currentOrder, forKey: "currentOrder")
    }

    var starsText: String {
        stars.formatted(.number.locale(Locale(identifier: "ar_SA")))
    }

    let icons = ["waterbottle", "banknote", "tag", "plus.circle", "cart"]

    let spots = [
        CGPoint(x: 0.73, y: 0.64),
        CGPoint(x: 0.60, y: 0.70),
        CGPoint(x: 0.43, y: 0.65),
        CGPoint(x: 0.27, y: 0.71),
        CGPoint(x: 0.14, y: 0.64)
    ]
    var name = UserDefaults.standard.string(forKey: "name") ?? "لولو"

     var gender = UserDefaults.standard.string(forKey: "gender") ?? "بنت"

     var balance = UserDefaults.standard.object(forKey: "balance") as? Int ?? 20

     var dailyAllowance = UserDefaults.standard.bool(forKey: "dailyAllowance")

     var childCanEdit = UserDefaults.standard.bool(forKey: "childCanEdit")

     var isCustomAmount = false
    
     var progressText: String {
         "المستوى \(min(currentOrder, 5).formatted(.number.locale(arabic))) من ٥"
     }

     func reset() {
         currentOrder = 1
         UserDefaults.standard.set(1, forKey: "currentOrder")
     }

     var showName = false
     var showReset = false

     let amounts = [20, 40, 50, 100]
     let genders = ["ولد", "بنت"]
     let arabic = Locale(identifier: "ar_SA")

     func save() {
         UserDefaults.standard.set(name, forKey: "name")
         UserDefaults.standard.set(gender, forKey: "gender")
         UserDefaults.standard.set(balance, forKey: "balance")
         UserDefaults.standard.set(dailyAllowance, forKey: "dailyAllowance")
         UserDefaults.standard.set(childCanEdit, forKey: "childCanEdit")
     }
}

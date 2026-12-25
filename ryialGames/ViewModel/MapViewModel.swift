import Foundation
import Observation

enum LevelState {
    case locked, current, done
}

@Observable
class MapViewModel {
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
}

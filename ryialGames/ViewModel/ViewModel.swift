import SwiftUI
import Combine

struct GameLevelItem: Identifiable, Hashable {
    let id = UUID()
    let number: Int
    let title: String
    let iconName: String
    let completedRounds: Int
    let totalRounds: Int = 5

    var isCompleted: Bool { completedRounds >= totalRounds }
}

@MainActor
final class MapHomeViewModel: ObservableObject {
    @Published var levels: [GameLevelItem]
    @Published var selectedLevel: GameLevelItem
    @Published var showParentSettings = false
    @Published var showWallet = false
    @Published var activeGameLevel: GameLevelItem?
    
    init() {
        let initial = [
            GameLevelItem(number: 1, title: "عدّ معي", iconName: "WaterBottle", completedRounds: 5),
            GameLevelItem(number: 2, title: "اعرف الريال", iconName: "banknote", completedRounds: 3),
            GameLevelItem(number: 3, title: "أغلى أو أرخص؟", iconName: "tag.fill", completedRounds: 0),
            GameLevelItem(number: 4, title: "ادفع بريال زيادة", iconName: "plus.circle.fill", completedRounds: 0),
            GameLevelItem(number: 5, title: "السلة", iconName: "cart.fill", completedRounds: 0)
        ]
        self.levels = initial
        self.selectedLevel = initial.first(where: { !$0.isCompleted }) ?? initial.last!
        
        var allCompleted: Bool {
            levels.allSatisfy(\.isCompleted)
        }
        
        var totalStars: Int {
            levels.reduce(0) { $0 + $1.completedRounds }
        }
        
        var bubbleText: String {
            allCompleted ? "خلصنا كلها!" : "يلا نجهّز فلوسنا!"
        }
        
        var missionSubtitle: String {
            allCompleted ? "خلصنا كل المستويات" : "مهمتك الآن"
        }
        
        var missionTitle: String {
            allCompleted ? "نلعب مرة ثانية" : selectedLevel.title
        }
        
        func isLevelUnlocked(_ level: GameLevelItem) -> Bool {
            if level.number == 1 { return true }
            guard let prev = levels.first(where: { $0.number == level.number - 1 }) else { return false }
            return prev.isCompleted
        }
        
        func tapLevel(_ level: GameLevelItem) {
            guard isLevelUnlocked(level) else { return }
            selectedLevel = level
        }
        
        func startGame() {
            activeGameLevel = allCompleted ? levels[0] : selectedLevel
        }
    }
}

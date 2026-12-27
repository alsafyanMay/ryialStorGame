//
//  GameRewardViewModel.swift
//  ryialGames
//
//  ViewModel: يجهز اللي تعرضه صفحة التحفيز، ويستقبل ضغطات الأزرار.
//

import Combine
import Foundation

@MainActor
final class GameRewardViewModel: ObservableObject {
    @Published private(set) var reward: GameReward
    /// تبدأ مخفية، وتطلع النجوم لما تنفتح الصفحة.
    @Published private(set) var starsShown = false

    private let onHome: () -> Void
    private let onPlayAgain: () -> Void
    private let onNextLevel: (() -> Void)?

    init(reward: GameReward, onHome: @escaping () -> Void, onPlayAgain: @escaping () -> Void,
         onNextLevel: (() -> Void)? = nil) {
        self.reward = reward
        self.onHome = onHome
        self.onPlayAgain = onPlayAgain
        self.onNextLevel = onNextLevel
    }

    func pageAppeared() { starsShown = true }

    /// فيه مستوى بعد هذا؟ في آخر مستوى يصير الزر «نرجع للمدينة».
    var hasNextLevel: Bool { onNextLevel != nil }
    var mainTitle: String { hasNextLevel ? "المستوى التالي" : "نرجع للمدينة" }

    /// الزر الكبير.
    func mainTapped() { (onNextLevel ?? onHome)() }

    /// زر «المدينة» اللي فوق.
    func goHome() { onHome() }

    /// زر «نلعب مرة ثانية».
    func playAgain() { onPlayAgain() }
}

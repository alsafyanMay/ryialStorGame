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

    init(reward: GameReward, onHome: @escaping () -> Void, onPlayAgain: @escaping () -> Void) {
        self.reward = reward
        self.onHome = onHome
        self.onPlayAgain = onPlayAgain
    }

    func pageAppeared() { starsShown = true }

    /// زر «نرجع للمدينة» وزر «المدينة».
    func goHome() { onHome() }

    /// زر «نلعب مرة ثانية».
    func playAgain() { onPlayAgain() }
}

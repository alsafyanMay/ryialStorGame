import Combine
import Foundation
import SwiftUI

/// الـViewModel حق المستوى ٥: ياخذ ضغطات الشاشات، يمررها لقواعد اللعبة (`BasketGame`)،
/// يحفظ ويشغل الصوت. اللي تعرضه الشاشات موجود في `Level5ViewModel+Display.swift`.
@MainActor
final class Level5ViewModel: ObservableObject {
    @Published private(set) var game: BasketGame
    @Published private(set) var showsHelp = false

    private var record: Level5Record
    private let store: Level5Store
    private let voiceEnabled: Bool
    private let speech = SpeechPlayer()
    private let onCompleted: (BasketGame) -> Void

    init(store: Level5Store = Level5Store(),
         voiceEnabled: Bool = true,
         onCompleted: @escaping (BasketGame) -> Void = { _ in }) {
        let record = store.load()
        self.store = store
        self.record = record
        self.voiceEnabled = voiceEnabled
        self.onCompleted = onCompleted
        self.game = record.savedGame ?? BasketGame()
    }

    /// للمعاينة (Preview) بس: يفتح على أي مرحلة، بدون صوت وبدون ما يلمس اللعبة المحفوظة.
    static func preview(_ play: (inout BasketGame) -> Void = { _ in }) -> Level5ViewModel {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("level5-preview-\(UUID().uuidString).json")
        let viewModel = Level5ViewModel(store: Level5Store(fileURL: url), voiceEnabled: false)
        play(&viewModel.game)
        return viewModel
    }

    func start() {
        if voiceEnabled { speakPrompt() }
    }

    func stop() { speech.stop() }

    /// زر السماعة: يعيد التعليمات حتى لو الصوت التلقائي مقفل.
    func speakPrompt() { speech.speak(showsHelp ? BasketTexts.help : BasketTexts.spoken(game)) }

    func tapShelf(_ shelf: BasketGame.Shelf) { update { $0.tapShelf(shelf) } }
    func choose(_ size: BasketGame.ChipsSize) { update { $0.choose(size) } }
    func choose(_ drink: BasketGame.Drink) { update { $0.choose(drink) } }
    func dismissPopup() { update { $0.dismissPopup() } }
    func goToCashier() { update { $0.goToCashier() } }
    func pay(_ money: BasketGame.Money) { update { $0.pay(money) } }
    func takeBag() { update { $0.takeBag() } }
    func finish() { update { $0.finish() } }

    /// يرجّع true إذا نطلع من المستوى.
    func goBack() -> Bool {
        var exits = false
        update { exits = $0.goBack() }
        return exits
    }

    func playAgain() { update { $0 = BasketGame() } }

    func openHelp() {
        speech.stop()
        showsHelp = true
    }

    func closeHelp() {
        showsHelp = false
        start()
    }

    private func update(_ change: (inout BasketGame) -> Void) {
        var next = game
        change(&next)
        guard next != game else { return }
        let justFinished = next.phase == .reward && game.phase != .reward
        withAnimation(.easeOut(duration: 0.25)) { game = next }
        if justFinished {
            record.recordCompletion(of: next, at: Date())
            onCompleted(next)
        } else {
            record.savedGame = next
        }
        store.save(record)
        if voiceEnabled { speakPrompt() }
    }
}

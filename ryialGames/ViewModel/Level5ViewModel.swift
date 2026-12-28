import Combine
import Foundation
import SwiftUI

/// الـViewModel حق المستوى ٥: ياخذ ضغطات الشاشات، يمررها لقواعد اللعبة (`BasketGame`)،
/// يحفظ ويشغل الصوت. اللي تعرضه الشاشات موجود في `Level5ViewModel+Display.swift`.
@MainActor
final class Level5ViewModel: ObservableObject {
    @Published private(set) var game: BasketGame
    @Published private(set) var showsHelp = false
    /// كم مرة انضغط زر المساعدة. مع كل ضغطة يهتز العنصر اللي عليه الدور.
    @Published private(set) var helpPresses = 0

    private var record: Level5Record
    private let store: Level5Store
    private let catalog: ShopCatalog
    private let voiceEnabled: Bool
    private let speech = SpeechPlayer()
    private let onCompleted: (Int) -> Void

    init(store: Level5Store = Level5Store(),
         catalog: ShopCatalog? = nil,
         voiceEnabled: Bool = true,
         onCompleted: @escaping (Int) -> Void = { _ in }) {
        let record = store.load()
        let catalog = catalog ?? .database
        self.store = store
        self.catalog = catalog
        self.record = record
        self.voiceEnabled = voiceEnabled
        self.onCompleted = onCompleted
        // لعبة محفوظة بأسعار قديمة ما نكملها، نبدأ نفس المرحلة من جديد.
        let saved = record.savedGame.flatMap { $0.items.allSatisfy(catalog.items.contains) ? $0 : nil }
        self.game = saved ?? catalog.newGame(record.stage)
    }

    /// للمعاينة (Preview) بس: يفتح على أي مرحلة، بدون صوت وبدون ما يلمس اللعبة المحفوظة.
    static func preview(_ stage: BasketGame.Stage = .two, _ play: (inout BasketGame) -> Void = { _ in }) -> Level5ViewModel {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("level5-preview-\(UUID().uuidString).json")
        let viewModel = Level5ViewModel(store: Level5Store(fileURL: url), catalog: .seed, voiceEnabled: false)
        viewModel.game = viewModel.catalog.newGame(stage)
        play(&viewModel.game)
        return viewModel
    }

    /// نجوم المستوى من أغلاط المراحل الثلاث.
    var stars: Int { LevelStars.count(mistakes: record.levelMistakes) }

    func start() {
        if voiceEnabled { speakPrompt() }
    }

    func stop() { speech.stop() }

    /// زر السماعة: يعيد التعليمات حتى لو الصوت التلقائي مقفل.
    func speakPrompt() {
        if showsHelp {
            speech.play([BasketTexts.helpRecording], orSpeak: BasketTexts.help)
        } else {
            speech.play(BasketTexts.recordings(game), orSpeak: BasketTexts.spoken(game))
        }
    }

    func tapShelf(_ shelf: BasketGame.Shelf) { update { $0.tapShelf(shelf) } }
    func choose(_ item: BasketGame.Item) { update { $0.choose(item) } }
    func dismissPopup() { update { $0.dismissPopup() } }
    func goToCashier() { update { $0.goToCashier() } }
    func pay(_ money: BasketGame.Cash) { update { $0.pay(money) } }
    func takeBag() { update { $0.takeBag() } }

    /// زر «التالي» بعد الكيس: المرحلة الجاية على طول، وصفحة التحفيز بعد آخر مرحلة بس.
    func finish() {
        guard game.phase == .bag, game.stage.next != nil else {
            update { $0.finish() }
            return
        }
        record.recordCompletion(of: game, at: Date())
        startNewGame()
    }

    /// يرجّع true إذا نطلع من المستوى.
    func goBack() -> Bool {
        var exits = false
        update { exits = $0.goBack() }
        return exits
    }

    /// بعد صفحة التحفيز نرجع للمرحلة الأولى.
    func playAgain() { startNewGame() }

    /// المرحلة اللي عليها الدور، بمنتجات غير اللي قبل.
    private func startNewGame() {
        let next = catalog.newGame(record.stage, avoiding: game.items)
        update { $0 = next }
    }

    /// زر المساعدة وقت اللعب.
    func showHelpHint() { helpPresses += 1 }

    /// صفحة «لولو تعلّمنا».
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
            onCompleted(stars)
        } else {
            record.savedGame = next
        }
        store.save(record)
        if voiceEnabled { speakPrompt() }
    }
}

// MARK: - للمعاينة

extension BasketGame {
    /// يجيب كل أغراض القائمة صح.
    mutating func collectAll() {
        while let item = nextItem {
            tapShelf(item.shelf)
            choose(item)
        }
    }

    /// يدفع كل المبلغ صح.
    mutating func payAll() {
        while phase == .cashier, let money = requestedMoney { pay(money) }
    }
}

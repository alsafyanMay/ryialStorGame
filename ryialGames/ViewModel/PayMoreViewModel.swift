
import SwiftUI
import Combine

class PayMoreViewModel: ObservableObject {

    @Published var currentQuestion = 0
    @Published var selectedProduct: Int? = nil

    @Published var showCorrect = false
    @Published var showWrong = false
    @Published var showFinished = false
    /// بعد الغلط: نبين لها الأرخص لين تجاوب صح.
    @Published var showsHint = false

    /// كم مرة غلطت في هذي اللعبة، ومنها النجوم.
    private(set) var mistakes = 0
    var stars: Int { LevelStars.count(mistakes: mistakes) }

    private let speech = SpeechPlayer()

    /// أسئلة هذي اللعبة، تتغير كل ما انلعب المستوى مرة ثانية.
    @Published private(set) var questions = PayMoreModel.newGame()

    var question: PayMoreQuestion {
        questions[currentQuestion]
    }

    var products: [CompareProduct] {
        question.products
    }

    // MARK: - الكلام

    /// كلام لولو فوق: السؤال، أو التلميح بعد الغلط.
    var prompt: String {
        guard showsHint, !showCorrect else { return "وش الأرخص؟" }
        let prices = products.map(\.price).sorted()
        return "\(BasketTexts.number(prices[0])) أقل من \(BasketTexts.number(prices[1]))"
    }

    var correctMessage: String {
        let name = products.first { $0.id == question.correctAnswer }?.name ?? ""
        return "صح! ال\(name) أرخص"
    }

    func speakPrompt() { speech.speak(prompt) }

    func stopSpeaking() { speech.stop() }

    // MARK: - اللعب

    func selectProduct(_ productID: Int) {

        guard selectedProduct == nil else { return }

        selectedProduct = productID

        if productID == question.correctAnswer {
            showCorrect = true
        } else {
            mistakes += 1
            showWrong = true
        }
    }

    func retry() {
        selectedProduct = nil
        showWrong = false
        showsHint = true
    }

    func nextQuestion() {

        guard showCorrect else { return }

        if currentQuestion < questions.count - 1 {

            currentQuestion += 1
            selectedProduct = nil
            showCorrect = false
            showWrong = false
            showsHint = false

        } else {

            RoundOrder.save(questions.map(\.pair), level: 3)
            showFinished = true
        }
    }

    func restartGame() {

        questions = PayMoreModel.newGame()
        mistakes = 0
        currentQuestion = 0
        selectedProduct = nil
        showCorrect = false
        showWrong = false
        showsHint = false
        showFinished = false
    }
}


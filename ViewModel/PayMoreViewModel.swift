
import SwiftUI
import Combine

class PayMoreViewModel: ObservableObject {

    @Published var currentQuestion = 0
    @Published var selectedProduct: Int? = nil

    @Published var showCorrect = false
    @Published var showWrong = false
    @Published var showFinished = false

    let questions = PayMoreModel.questions

    var question: PayMoreQuestion {
        questions[currentQuestion]
    }

    var products: [CompareProduct] {
        question.products
    }

    func selectProduct(_ productID: Int) {

        guard selectedProduct == nil else { return }

        selectedProduct = productID

        if productID == question.correctAnswer {
            showCorrect = true
        } else {
            showWrong = true
        }
    }

    func retry() {
        selectedProduct = nil
        showWrong = false
    }

    func nextQuestion() {

        guard showCorrect else { return }

        if currentQuestion < questions.count - 1 {

            currentQuestion += 1
            selectedProduct = nil
            showCorrect = false
            showWrong = false

        } else {

            showFinished = true
        }
    }

    func restartGame() {

        currentQuestion = 0
        selectedProduct = nil
        showCorrect = false
        showWrong = false
        showFinished = false
    }
}


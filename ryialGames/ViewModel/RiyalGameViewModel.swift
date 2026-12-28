//
//  RiyalGameViewModel.swift
//  ryialGames
//
//  Created by Amal Alqahtani on 14/07/1448 AH.
//

import SwiftUI
import Combine

class RiyalGameViewModel: ObservableObject {

    @Published var currentQuestionIndex = 0
    @Published var selectedAnswer: Int? = nil
    @Published var showRetry = false
    @Published var showHelp = false
    @Published var showFinished = false
    @Published var isSoundOn = true
    @Published var completedQuestions = 0

    @Published var displayedAnswers: [Int] = []

    /// ترتيب هذي اللعبة، يتغير كل ما انلعب المستوى مرة ثانية.
    @Published private(set) var questions = RiyalGameViewModel.newQuestions()

    private static func newQuestions() -> [RiyalGameModel] {
        RoundOrder.next(RiyalGameModel.questions, level: 2) { $0.correctAnswer }
    }

    /// كم مرة غلطت في هذي اللعبة، ومنها النجوم.
    private(set) var mistakes = 0
    var stars: Int { LevelStars.count(mistakes: mistakes) }

    var question: RiyalGameModel {
        questions[currentQuestionIndex]
    }

    init() {
        shuffleAnswers()
    }

    // MARK: Shuffle Answers

    private func shuffleAnswers() {
        displayedAnswers = question.answers.shuffled()
    }

    // MARK: Check Answer

    func checkAnswer(_ answer: Int) {

        guard selectedAnswer == nil else { return }

        selectedAnswer = answer

        if answer == question.correctAnswer {

            completedQuestions += 1

        } else {

            mistakes += 1
            showRetry = true
        }
    }

    // MARK: Retry

    func retry() {

        selectedAnswer = nil
        showRetry = false
    }

    // MARK: Next Question

    func nextQuestion() {

        guard selectedAnswer == question.correctAnswer else {
            return
        }

        if currentQuestionIndex < questions.count - 1 {

            currentQuestionIndex += 1

            selectedAnswer = nil
            showRetry = false

            shuffleAnswers()

        } else {

            RoundOrder.save(questions.map { String($0.correctAnswer) }, level: 2)
            showFinished = true
        }
    }

    // MARK: Restart Game

    func restartGame() {

        questions = Self.newQuestions()
        mistakes = 0
        currentQuestionIndex = 0
        selectedAnswer = nil
        completedQuestions = 0

        showRetry = false
        showHelp = false
        showFinished = false

        shuffleAnswers()
    }

    // MARK: Toggle Sound

    func toggleSound() {

        isSoundOn.toggle()
    }
}

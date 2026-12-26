//
//  RiyalGameViewModel.swift
//  ryialGames
//
//  Created by Amal Alqahtani on 14/07/1448 AH.
//


import SwiftUI
import Combine
import AVFoundation

class RiyalGameViewModel: ObservableObject {

    @Published var currentQuestionIndex = 0
    @Published var selectedAnswer: Int? = nil

    @Published var showRetry = false
    @Published var showHelp = false
    @Published var showFinished = false

    @Published var isSoundOn = true
    @Published var completedQuestions = 0

    let questions = RiyalGameModel.questions

    private let speech = AVSpeechSynthesizer()

    var question: RiyalGameModel {
        questions[currentQuestionIndex]
    }

    func checkAnswer(_ answer: Int) {

        guard selectedAnswer == nil else { return }

        selectedAnswer = answer

        if answer == question.correctAnswer {

            completedQuestions += 1
            speak("أحسنت! إجابة صحيحة")

        } else {

            showRetry = true
            speak("قريب! حاولي مرة ثانية")
        }
    }

    func retry() {

        selectedAnswer = nil
        showRetry = false
    }

    func nextQuestion() {

        guard selectedAnswer == question.correctAnswer else {
            return
        }

        if currentQuestionIndex < questions.count - 1 {

            currentQuestionIndex += 1
            selectedAnswer = nil

        } else {

            showFinished = true
        }
    }

    func restartGame() {

        currentQuestionIndex = 0
        selectedAnswer = nil
        completedQuestions = 0

        showRetry = false
        showHelp = false
        showFinished = false
    }

    func toggleSound() {

        isSoundOn.toggle()

        if !isSoundOn {
            speech.stopSpeaking(at: .immediate)
        }
    }

    func speak(_ message: String) {

        guard isSoundOn else { return }

        speech.stopSpeaking(at: .immediate)

        let utterance = AVSpeechUtterance(
            string: message
        )

        utterance.voice = AVSpeechSynthesisVoice(
            language: "ar-SA"
        )

        utterance.rate = 0.48

        speech.speak(utterance)
    }
}

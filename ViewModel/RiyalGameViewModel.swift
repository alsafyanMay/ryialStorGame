//
//  RiyalGameViewModel.swift
//  ryialGames
//
//  Created by Amal Alqahtani on 14/07/1448 AH.
//

import SwiftUI
import Combine

class RiyalGameViewModel: ObservableObject {

    @Published var selectedAnswer: Int? = nil
    @Published var showRetry = false
    @Published var showSuccess = false
    @Published var showHelp = false
    @Published var isSoundOn = false

    let question = RiyalGameModel.sample

    func checkAnswer(_ answer: Int) {

        guard selectedAnswer == nil else { return }

        selectedAnswer = answer

        if answer == question.correctAnswer {
            showSuccess = true
        } else {
            showRetry = true
        }
    }

    func retry() {
        selectedAnswer = nil
        showRetry = false
    }

    func nextQuestion() {
        selectedAnswer = nil
        showSuccess = false
    }
}

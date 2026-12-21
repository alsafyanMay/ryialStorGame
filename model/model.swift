//
//  model.swift
//  ryialGames
//
//  Created by Amal Alqahtani on 14/07/1448 AH.
//
import Foundation

struct RiyalGameModel {

    let question: String
    let correctAnswer: Int
    let answers: [Int]

    static let sample = RiyalGameModel(
        question: "كم ريال هذي الورقة؟",
        correctAnswer: 10,
        answers: [10, 5]
    )
}

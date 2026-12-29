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
    let moneyImageName: String

    static let questions: [RiyalGameModel] = [

        // Stage 1: One Riyal
        RiyalGameModel(
            question: "كم ريال هذي العملة؟",
            correctAnswer: 1,
            answers: [1, 2],
            moneyImageName: "coin1Image"
        ),

        // Stage 2: Two Riyals
        RiyalGameModel(
            question: "كم ريال هذي العملة؟",
            correctAnswer: 2,
            answers: [2, 5],
            moneyImageName: "coin2Image"
        ),

        // Stage 3: Five Riyals
        RiyalGameModel(
            question: "كم ريال هذي الورقة؟",
            correctAnswer: 5,
            answers: [5, 10],
            moneyImageName: "banknote5Image"
        ),

        // Stage 4: Ten Riyals
        RiyalGameModel(
            question: "كم ريال هذي الورقة؟",
            correctAnswer: 10,
            answers: [10, 50],
            moneyImageName: "banknoteImage"
        ),

        // Stage 5: Fifty Riyals
        RiyalGameModel(
            question: "كم ريال هذي الورقة؟",
            correctAnswer: 50,
            answers: [50, 100],
            moneyImageName: "banknote50Image"
        ),

        // Stage 6: One Hundred Riyals
        RiyalGameModel(
            question: "كم ريال هذي الورقة؟",
            correctAnswer: 100,
            answers: [100, 50],
            moneyImageName: "banknote100Image"
        )
    ]
}

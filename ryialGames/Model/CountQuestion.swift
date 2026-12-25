//
//  CountQuestion.swift
//  ryialGames
//
//  Created by Massah Abdulaziz Katzah on 16/07/1448 AH.
//

import Foundation

struct CountQuestion: Identifiable {
    let id = UUID()
    let totalItems: Int
    let options: [String]
    let correctAnswer: String
    let imageName: String
    let unitName: String
}

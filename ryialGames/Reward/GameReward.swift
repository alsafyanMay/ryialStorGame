//
//  GameReward.swift
//  ryialGames
//
//  Model: بيانات صفحة التحفيز.
//

import Foundation

nonisolated struct GameReward: Equatable {
    var title = "يا سلام!"
    /// الجملة اللي تحت النجوم، كل لعبة تكتب جملتها.
    let message: String
    /// كم نجمة ذهبية من ٣، والباقي باهت.
    var stars = 3
}

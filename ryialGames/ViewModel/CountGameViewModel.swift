//
//  CountGameViewModel.swift
//  ryialGames
//
//  Created by Massah Abdulaziz Katzah on 16/07/1448 AH.
//

import Observation

@Observable
class CountGameViewModel {
    // قائمة أسئلة المرحلة (5 أسئلة مطابقة لشرطات التقدّم)
    private static let allQuestions: [CountQuestion] = [
        CountQuestion(totalItems: 4, options: ["٣", "٤"], correctAnswer: "٤", imageName: "l5_nova_water", unitName: "علب"),
        CountQuestion(totalItems: 2, options: ["٢", "٣"], correctAnswer: "٢", imageName: "l5_nova_water", unitName: "علب"),
        CountQuestion(totalItems: 3, options: ["٣", "٤"], correctAnswer: "٣", imageName: "l5_nova_water", unitName: "علب"),
        CountQuestion(totalItems: 5, options: ["٤", "٥"], correctAnswer: "٥", imageName: "l5_nova_water", unitName: "علب"),
        CountQuestion(totalItems: 3, options: ["٢", "٣"], correctAnswer: "٣", imageName: "l5_nova_water", unitName: "علب")
    ]

    /// ترتيب هذي اللعبة، يتغير كل ما انلعب المستوى مرة ثانية.
    let questions = RoundOrder.next(CountGameViewModel.allQuestions, level: 1) { $0.totalItems }
    
    /// كم مرة غلطت في هذي اللعبة، ومنها النجوم.
    private(set) var mistakes = 0
    var stars: Int { LevelStars.count(mistakes: mistakes) }

    var currentIndex: Int = 0
    var isStageComplete: Bool = false
    
    // حالة العدّ والإجابة للسؤال الحالي
    var countedOrder: [Int] = []
    var selectedAnswer: String? = nil
    var showRetryModal: Bool = false
    var isGuidedRetry: Bool = false
    
    var currentQuestion: CountQuestion {
        questions[currentIndex]
    }
    
    var totalItems: Int { currentQuestion.totalItems }
    var options: [String] { currentQuestion.options }
    var correctAnswer: String { currentQuestion.correctAnswer }
    var isLastQuestion: Bool { currentIndex == questions.count - 1 }
    
    var isCountingComplete: Bool {
        countedOrder.count == totalItems
    }
    
    var isCorrect: Bool {
        selectedAnswer == correctAnswer
    }
    
    // النص المتغير داخل فقاعة الشخصية
    var promptText: String {
        isCountingComplete ? "عدّينا \(arabicDigit(for: totalItems))! كم العدد؟" : "كمل العد"
    }
    
    // نص شارة النجاح
    var successText: String {
        "صح! \(correctAnswer) \(currentQuestion.unitName)"
    }
    
    // تسجيل عدّ القارورة عند اللمس
    func countItem(at index: Int) {
        guard !countedOrder.contains(index) else { return }
        countedOrder.append(index)
    }
    
    // الرقم العربي اللي يظهر فوق القارورة
    func countLabel(for index: Int) -> String? {
        guard let position = countedOrder.firstIndex(of: index) else { return nil }
        return arabicDigit(for: position + 1)
    }
    
    // التعامل مع الضغط على أحد الخيارات
    func selectAnswer(_ answer: String) {
        guard !isCorrect else { return }
        if isGuidedRetry && answer != correctAnswer { return }
        
        if answer == correctAnswer {
            selectedAnswer = answer
            showRetryModal = false
        } else {
            mistakes += 1
            showRetryModal = true
        }
    }
    
    // عند الضغط على زر "نجرب" داخل النافذة المنبثقة
    func dismissRetryModal() {
        showRetryModal = false
        isGuidedRetry = true
    }
    
    // الانتقال للسؤال التالي وتصفير الحالة
    func nextQuestion() {
        guard currentIndex < questions.count - 1 else {
            RoundOrder.save(questions.map { String($0.totalItems) }, level: 1)
            isStageComplete = true
            return
        }
        currentIndex += 1
        countedOrder = []
        selectedAnswer = nil
        showRetryModal = false
        isGuidedRetry = false
    }
    
    private func arabicDigit(for number: Int) -> String {
        let digits = ["١", "٢", "٣", "٤", "٥", "٦", "٧", "٨", "٩"]
        let index = number - 1
        return digits.indices.contains(index) ? digits[index] : "\(number)"
    }
}

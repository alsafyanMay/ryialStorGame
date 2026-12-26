import Foundation
import Observation
import SwiftData
import AVKit


enum LevelState {
    case locked, current, done
}

@Observable
class ViewModel {
    var showSettings = false
    var entered = ""
    var isUnlocked = false
    var isWrong = false
    private let starsPerRound = 5
    private(set) var stars = 0
    var showName = false
    var showReset = false
    let titles = ["أسلّم", "آخذ الأغراض", "أدفع", "أنتظر الباقي", "آخذ الكيس"]
    let numbers = ["١", "٢", "٣", "٤", "٥"]
    let starts: [Double] = [0, 4, 19, 24, 29]
    let amounts = [20, 40, 50, 100]
    let genders = ["ولد", "بنت"]
    let arabic = Locale(identifier: "ar_SA")
    var currentStep = 0
    let keys = ["١", "٢", "٣", "٤", "٥", "٦", "٧", "٨", "٩", "", "٠", "delete"]
    let pin = "١٢٣٤"
    let player = AVPlayer()
    init() {
           // نجيب الفيديو من المشروع
           if let url = Bundle.main.url(forResource: "grocery", withExtension: "mp4") {
               player.replaceCurrentItem(with: AVPlayerItem(url: url))
           }

           // كل ربع ثانية نشوف الفيديو وين وصل
           let interval = CMTime(seconds: 0.25, preferredTimescale: 600)
           player.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
               self?.updateStep(seconds: time.seconds)
           }
       }

       // نختار آخر خطوة بدأ وقتها
       func updateStep(seconds: Double) {
           for i in 0..<starts.count {
               if seconds >= starts[i] {
                   currentStep = i
               }
           }
       }

       // الانتقال لخطوة معيّنة
       func goToStep(_ i: Int) {
           currentStep = i
           player.seek(to: CMTime(seconds: starts[i], preferredTimescale: 600),
                       toleranceBefore: .zero, toleranceAfter: .zero)
           player.play()
       }

       // إعادة الفيديو من البداية
       func replay() {
           goToStep(0)
       }
    var currentOrder = max(UserDefaults.standard.integer(forKey: "currentOrder"), 1)
    

    var selectedOrder = min(max(UserDefaults.standard.integer(forKey: "currentOrder"), 1), 5)

    let images = ["level1", "level2", "level3", "level4", "level5"]
    
    var starsText: String {
        stars.formatted(.number.locale(Locale(identifier: "ar_SA")))
    }

    let icons = ["waterbottle", "banknote", "tag", "plus.circle", "cart"]

    let spots = [
        CGPoint(x: 0.73, y: 0.64),
        CGPoint(x: 0.60, y: 0.70),
        CGPoint(x: 0.43, y: 0.65),
        CGPoint(x: 0.27, y: 0.71),
        CGPoint(x: 0.14, y: 0.64)
    ]
    var name = UserDefaults.standard.string(forKey: "name") ?? "لولو"

     var gender = UserDefaults.standard.string(forKey: "gender") ?? "بنت"

     var balance = UserDefaults.standard.object(forKey: "balance") as? Int ?? 20

     var dailyAllowance = UserDefaults.standard.bool(forKey: "dailyAllowance")

     var childCanEdit = UserDefaults.standard.bool(forKey: "childCanEdit")

     var isCustomAmount = false
    
     var progressText: String {
         "المستوى \(min(currentOrder, 5).formatted(.number.locale(arabic))) من ٥"
     }

    func select(_ order: Int) {
        selectedOrder = order
    }

    func shortTitle(_ title: String) -> String {
        String(title.split(separator: ".").last ?? "").trimmingCharacters(in: .whitespaces)
    }

    func state(of order: Int) -> LevelState {
        if order < currentOrder {
            return .done
        } else if order == currentOrder {
            return .current
        } else {
            return .locked
        }
    }

    func complete(_ order: Int) {
        guard state(of: order) == .current else { return }
        currentOrder += 1
        selectedOrder = min(currentOrder, icons.count)
        UserDefaults.standard.set(currentOrder, forKey: "currentOrder")
    }

    

     func reset() {
         currentOrder = 1
         UserDefaults.standard.set(1, forKey: "currentOrder")
     }


     func save() {
         UserDefaults.standard.set(name, forKey: "name")
         UserDefaults.standard.set(gender, forKey: "gender")
         UserDefaults.standard.set(balance, forKey: "balance")
         UserDefaults.standard.set(dailyAllowance, forKey: "dailyAllowance")
         UserDefaults.standard.set(childCanEdit, forKey: "childCanEdit")
     }
     

     func tap(_ key: String) {
         isWrong = false

         if key == "delete" {
             entered = String(entered.dropLast())
             return
         }

         entered += key

         if entered.count == 4 {
             if entered == pin {
                 isUnlocked = true
             } else {
                 isWrong = true
                 entered = ""
             }
         }
     }
    func loadStars(context: ModelContext) {
            let descriptor = FetchDescriptor<Round>(
                predicate: #Predicate { $0.isCompleted == true }
            )
            let completed = (try? context.fetchCount(descriptor)) ?? 0
            stars = completed * starsPerRound
        }

        func finishRound(_ round: Round, context: ModelContext) {
            guard !round.isCompleted else { return } // ما تنحسب مرتين

            round.isCompleted = true
            do {
                try context.save()
                loadStars(context: context)
            } catch {
                round.isCompleted = false
                print("فشل حفظ الجولة: \(error)")
            }
        }
    
}

import SwiftUI

/// صفحة التحفيز بعد المستوى ٥.
struct RewardView: View {
    /// كم نجمة ذهبية من ٣، والباقي باهت.
    var stars = 3
    let onHome: () -> Void
    let onPlayAgain: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var starsShown = false

    private let coins: [(CGFloat, CGFloat, CGFloat)] = [
        (85, 225, 50), (491, 201, 58), (539, 409, 42), (60, 410, 40), (679, 149, 42), (1055, 125, 50)]
    private let starSpots: [(CGFloat, CGFloat, CGFloat, CGFloat)] = [
        (966, 329, 66, 63), (850, 322, 79, 75), (746, 329, 66, 63)]

    var body: some View {
        ZStack {
            Image("l5_reward_background").resizable().place(0, 0, 1180, 820)
            ForEach(0..<coins.count, id: \.self) { i in
                L5Image("coin_1").place(coins[i].0, coins[i].1, coins[i].2, coins[i].2)
            }
            L5Image("girl").place(180, 218, 250, 616)
            L5Card(radius: 38, shadow: L5.light, depth: 8).place(640, 200, 500, 470)
            L5Text("يا سلام!", 52).place(640, 222, 500, 78)
            ForEach(0..<starSpots.count, id: \.self) { i in
                ZStack {
                    let color = i < stars ? L5.gold : L5.wall
                    Star().fill(color)
                    Star().line(color, 6)
                }
                .scaleEffect(starsShown ? 1 : 0.1)
                .opacity(starsShown ? 1 : 0)
                .animation(reduceMotion ? nil : .spring(response: 0.5, dampingFraction: 0.55).delay(Double(i) * 0.2),
                           value: starsShown)
                .place(starSpots[i].0, starSpots[i].1, starSpots[i].2, starSpots[i].3)
            }
            L5Text("اشترينا من البقالة", 28).place(640, 428, 500, 42)
            Button(action: onHome) {
                ZStack {
                    L5Card(radius: 26, fill: L5.deep, shadow: L5.light, depth: 6)
                    HStack(spacing: 18) {
                        L5Text("نرجع للمدينة", 28, color: .white)
                        PolyLine.chevronRight.line(.white, 3.3).frame(width: 8, height: 16)
                    }
                }
            }
            .buttonStyle(PressStyle())
            .place(680, 490, 420, 80)
            .accessibilityLabel("نرجع للمدينة")
            Button(action: onPlayAgain) {
                ZStack {
                    RoundedRectangle(cornerRadius: 26).fill(L5.tint)
                    HStack(spacing: 13) {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundColor(L5.deep)
                        L5Text("نلعب مرة ثانية", 23, color: L5.deep)
                    }
                }
            }
            .buttonStyle(PressStyle())
            .place(680, 586, 420, 64)
            .accessibilityLabel("نلعب مرة ثانية")
            Button(action: onHome) {
                ZStack {
                    L5Card(radius: 26)
                    HStack(spacing: 8) {
                        L5Text("المدينة", 20, color: L5.deep)
                        Image(systemName: "house")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundColor(L5.deep)
                    }
                }
            }
            .buttonStyle(PressStyle())
            .place(1016, 34, 140, 52)
            .accessibilityLabel("المدينة")
        }
        .onAppear { starsShown = true }
    }
}

//
//  GameRewardView.swift
//  ryialGames
//
//  View: صفحة التحفيز المشتركة لكل الألعاب. المجلد هذا كامل بنفسه وما يعتمد على ملفات ثانية.
//

import CoreText
import Foundation
import SwiftUI

/// تنفتح بعد أي لعبة:
///
///     GameRewardView(message: "عدّينا كل العلب", onHome: { ... }, onPlayAgain: { ... }, onNextLevel: { ... })
///
/// بدون `onNextLevel` (آخر مستوى) يصير الزر الكبير «نرجع للمدينة».
struct GameRewardView: View {
    @StateObject private var viewModel: GameRewardViewModel

    init(message: String, stars: Int = 3, onHome: @escaping () -> Void, onPlayAgain: @escaping () -> Void,
         onNextLevel: (() -> Void)? = nil) {
        _ = RewardFont.registerOnce
        _viewModel = StateObject(wrappedValue: GameRewardViewModel(
            reward: GameReward(message: message, stars: stars), onHome: onHome, onPlayAgain: onPlayAgain,
            onNextLevel: onNextLevel))
    }

    var body: some View {
        GeometryReader { geo in
            // التصميم 1180×820، ويكبر ويصغر مع الشاشة.
            let scale = min(geo.size.width / 1180, geo.size.height / 820)
            ZStack {
                VStack(spacing: 0) {
                    Color(reward: 0xEFE9F6)
                    RewardColor.deep
                }
                .ignoresSafeArea()
                RewardContent(viewModel: viewModel)
                    .frame(width: 1180, height: 820)
                    .scaleEffect(scale)
                    .position(x: geo.size.width / 2, y: geo.size.height / 2)
            }
        }
        .ignoresSafeArea()
        .environment(\.layoutDirection, .leftToRight)
    }
}

private struct RewardContent: View {
    @ObservedObject var viewModel: GameRewardViewModel

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let coins: [(CGFloat, CGFloat, CGFloat)] = [
        (85, 225, 50), (491, 201, 58), (539, 409, 42), (60, 410, 40), (679, 149, 42), (1055, 125, 50)]
    private let stars: [(CGFloat, CGFloat, CGFloat, CGFloat)] = [
        (966, 329, 66, 63), (850, 322, 79, 75), (746, 329, 66, 63)]

    var body: some View {
        ZStack {
            Image("reward_background").resizable().rewardPlace(0, 0, 1180, 820)
            ForEach(0..<coins.count, id: \.self) { i in
                Image("reward_coin").resizable().scaledToFit().rewardPlace(coins[i].0, coins[i].1, coins[i].2, coins[i].2)
            }
            Image("reward_girl").resizable().scaledToFit().rewardPlace(180, 218, 250, 616)
            RewardCard(radius: 38, shadow: RewardColor.light, depth: 8).rewardPlace(640, 200, 500, 470)
            RewardText(viewModel.reward.title, 52).rewardPlace(640, 222, 500, 78)
            ForEach(0..<stars.count, id: \.self) { i in
                ZStack {
                    let color = i < viewModel.reward.stars ? RewardColor.gold : RewardColor.emptyStar
                    RewardStar().fill(color)
                    RewardStar().stroke(color, style: StrokeStyle(lineWidth: 6, lineCap: .round, lineJoin: .round, dash: []))
                }
                .scaleEffect(viewModel.starsShown ? 1 : 0.1)
                .opacity(viewModel.starsShown ? 1 : 0)
                .animation(reduceMotion ? nil : .spring(response: 0.5, dampingFraction: 0.55).delay(Double(i) * 0.2),
                           value: viewModel.starsShown)
                .rewardPlace(stars[i].0, stars[i].1, stars[i].2, stars[i].3)
            }
            RewardText(viewModel.reward.message, 28).rewardPlace(640, 428, 500, 42)
            Button { viewModel.mainTapped() } label: {
                ZStack {
                    RewardCard(radius: 26, fill: RewardColor.deep, shadow: RewardColor.light, depth: 6)
                    HStack(spacing: 18) {
                        // «التالي» سهمه على اليسار ويأشر لليسار، والرجوع على اليمين
                        if viewModel.hasNextLevel { chevron.rotationEffect(.degrees(180)) }
                        RewardText(viewModel.mainTitle, 28, color: .white)
                        if !viewModel.hasNextLevel { chevron }
                    }
                }
            }
            .buttonStyle(RewardPressStyle())
            .rewardPlace(680, 490, 420, 80)
            .accessibilityLabel(viewModel.mainTitle)
            Button { viewModel.playAgain() } label: {
                ZStack {
                    RoundedRectangle(cornerRadius: 26).fill(RewardColor.tint)
                    HStack(spacing: 13) {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundColor(RewardColor.deep)
                        RewardText("نلعب مرة ثانية", 23, color: RewardColor.deep)
                    }
                }
            }
            .buttonStyle(RewardPressStyle())
            .rewardPlace(680, 586, 420, 64)
            .accessibilityLabel("نلعب مرة ثانية")
            Button { viewModel.goHome() } label: {
                ZStack {
                    RewardCard(radius: 26)
                    HStack(spacing: 8) {
                        RewardText("المدينة", 20, color: RewardColor.deep)
                        Image(systemName: "house")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundColor(RewardColor.deep)
                    }
                }
            }
            .buttonStyle(RewardPressStyle())
            .rewardPlace(1016, 34, 140, 52)
            .accessibilityLabel("المدينة")
        }
        .onAppear { viewModel.pageAppeared() }
    }

    private var chevron: some View {
        RewardChevron()
            .stroke(Color.white, style: StrokeStyle(lineWidth: 3.3, lineCap: .round, lineJoin: .round, dash: []))
            .frame(width: 8, height: 16)
    }
}

// MARK: - أدوات الصفحة

private enum RewardColor {
    static let deep = Color(reward: 0x4A2E6F)
    static let light = Color(reward: 0xA98BC9)
    static let softShadow = Color(reward: 0xCBBBE0)
    static let tint = Color(reward: 0xF1ECF7)
    static let ink = Color(reward: 0x221A2C)
    static let gold = Color(reward: 0xC9A24A)
    static let emptyStar = Color(reward: 0xE3D8F0)
}

private extension Color {
    init(reward hex: UInt32) {
        self.init(red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255)
    }
}

private extension View {
    /// يحط العنصر بإحداثيات التصميم: x و y لأعلى اليسار.
    func rewardPlace(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat) -> some View {
        frame(width: width, height: height).position(x: x + width / 2, y: y + height / 2)
    }
}

private struct RewardText: View {
    let text: String
    let size: CGFloat
    let color: Color

    init(_ text: String, _ size: CGFloat, color: Color = RewardColor.ink) {
        self.text = text
        self.size = size
        self.color = color
    }

    var body: some View {
        Text(text)
            .font(.custom("IBMPlexSansArabic-Bold", fixedSize: size))
            .foregroundColor(color)
            .lineLimit(1)
            .fixedSize()
            .environment(\.layoutDirection, .rightToLeft)
    }
}

/// بطاقة لها حافة سفلية ملونة.
private struct RewardCard: View {
    let radius: CGFloat
    var fill = Color.white
    var shadow = RewardColor.softShadow
    var depth: CGFloat = 4

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: radius).fill(shadow).offset(y: depth)
            RoundedRectangle(cornerRadius: radius).fill(fill)
        }
    }
}

private struct RewardPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .offset(y: configuration.isPressed ? 4 : 0)
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
    }
}

nonisolated private struct RewardStar: Shape {
    func path(in rect: CGRect) -> Path {
        let points: [(CGFloat, CGFloat)] = [
            (0.5, 0), (0.653, 0.333), (1, 0.383), (0.747, 0.639), (0.811, 1),
            (0.5, 0.828), (0.189, 1), (0.253, 0.639), (0, 0.383), (0.347, 0.333)]
        var path = Path()
        for (i, p) in points.enumerated() {
            let q = CGPoint(x: rect.minX + p.0 * rect.width, y: rect.minY + p.1 * rect.height)
            if i == 0 { path.move(to: q) } else { path.addLine(to: q) }
        }
        path.closeSubpath()
        return path
    }
}

nonisolated private struct RewardChevron: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        return path
    }
}

/// يسجّل الخط من ملفات المجلد، فما نحتاج نعدّل Info.plist.
private enum RewardFont {
    static let registerOnce: Void = {
        guard let url = Bundle.main.url(forResource: "RewardFont-Bold", withExtension: "ttf") else { return }
        CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
    }()
}

#Preview("فيه مستوى تالي", traits: .landscapeLeft) {
    GameRewardView(message: "عدّينا كل العلب", onHome: {}, onPlayAgain: {}, onNextLevel: {})
}

#Preview("نجمتين", traits: .landscapeLeft) {
    GameRewardView(message: "عدّينا كل العلب", stars: 2, onHome: {}, onPlayAgain: {}, onNextLevel: {})
}

#Preview("آخر مستوى", traits: .landscapeLeft) {
    GameRewardView(message: "اشترينا من البقالة", onHome: {}, onPlayAgain: {})
}

//
//  level5.swift
//  ryialGames
//
//  المستوى ٥: السلة والكاشير
//

import SwiftUI

/// مدخل المستوى ٥. هذا الوحيد اللي يحتاجه باقي التيم:
///
///     Level5(onExit: { ... }, onCompleted: { stars in ... })
struct Level5: View {
    @StateObject private var viewModel: Level5ViewModel
    private let onExit: () -> Void

    /// - Parameters:
    ///   - voiceEnabled: من إعدادات الأهل، «صوت التعليمات».
    ///   - onExit: نرجع لصفحة المدينة.
    ///   - onCompleted: خلصت كل المراحل، ومعها عدد النجوم.
    init(voiceEnabled: Bool = true,
         onExit: @escaping () -> Void = {},
         onCompleted: @escaping (Int) -> Void = { _ in }) {
        _ = Level5Fonts.registerOnce
        self.onExit = onExit
        _viewModel = StateObject(wrappedValue: Level5ViewModel(voiceEnabled: voiceEnabled, onCompleted: onCompleted))
    }

    var body: some View {
        GeometryReader { geo in
            let scale = min(geo.size.width / L5.size.width, geo.size.height / L5.size.height)
            ZStack {
                VStack(spacing: 0) {
                    topColor
                    L5.deep
                }
                .ignoresSafeArea()
                Level5Screen(viewModel: viewModel, onExit: exit)
                    .frame(width: L5.size.width, height: L5.size.height)
                    .scaleEffect(scale)
                    .position(x: geo.size.width / 2, y: geo.size.height / 2)
            }
        }
        .ignoresSafeArea()
        // الإحداثيات مأخوذة من التصميم، فما نبيها تنقلب. كل نص يرجع لليمين داخل L5Text.
        .environment(\.layoutDirection, .leftToRight)
        .onAppear { viewModel.start() }
        .onDisappear { viewModel.stop() }
    }

    private var topColor: Color {
        if viewModel.showsHelp || viewModel.phase == .reward { return Color(l5: 0xEFE9F6) }
        return viewModel.phase == .shopping ? L5.light : L5.wall
    }

    private func exit() {
        viewModel.stop()
        if viewModel.phase == .reward { viewModel.playAgain(); viewModel.stop() }
        onExit()
    }
}

/// يختار الشاشة حسب مرحلة اللعبة.
struct Level5Screen: View {
    @ObservedObject var viewModel: Level5ViewModel
    let onExit: () -> Void

    var body: some View {
        ZStack {
            if viewModel.showsHelp {
                HelpView { viewModel.closeHelp() }
                TopBar(title: viewModel.title,
                       onBack: { viewModel.closeHelp() },
                       onSpeak: { viewModel.speakPrompt() },
                       onHelp: { viewModel.closeHelp() })
            } else {
                switch viewModel.phase {
                case .shopping: ShopView(viewModel: viewModel)
                case .cashier: CashierView(viewModel: viewModel)
                case .bag: BagView(viewModel: viewModel)
                case .reward: RewardView(stars: viewModel.stars, onHome: onExit) { viewModel.playAgain() }
                }
                if viewModel.phase != .reward {
                    TopBar(title: viewModel.title, stage: viewModel.stage,
                           onBack: { if viewModel.goBack() { onExit() } },
                           onSpeak: { viewModel.speakPrompt() },
                           onHelp: { viewModel.showHelpHint() })
                }
                if let popup = viewModel.popup {
                    PopupDim()
                    switch popup {
                    case .choose(let line): ProductChoiceView(viewModel: viewModel, options: line.options)
                    default: WrongShelfView(viewModel: viewModel)
                    }
                }
            }
        }
    }
}

extension Level5Screen {
    /// للمعاينة: نبدأ من أي مرحلة ونلعب عادي.
    static func preview(_ stage: BasketGame.Stage) -> some View {
        _ = Level5Fonts.registerOnce
        return Level5Screen(viewModel: .preview(stage), onExit: {})
            .frame(width: L5.size.width, height: L5.size.height)
            .environment(\.layoutDirection, .leftToRight)
    }
}

#Preview("المستوى ٥", traits: .landscapeLeft) {
    Level5(voiceEnabled: false)
}

#Preview("المرحلة ١", traits: .landscapeLeft) { Level5Screen.preview(.one) }
#Preview("المرحلة ٢", traits: .landscapeLeft) { Level5Screen.preview(.two) }
#Preview("المرحلة ٣", traits: .landscapeLeft) { Level5Screen.preview(.three) }

#Preview("صفحة التحفيز", traits: .landscapeLeft) {
    RewardView(onHome: {}, onPlayAgain: {})
        .frame(width: L5.size.width, height: L5.size.height)
        .environment(\.layoutDirection, .leftToRight)
}

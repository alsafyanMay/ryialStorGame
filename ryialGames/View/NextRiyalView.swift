//
//  NextRiyalView.swift
//  متجر الريال - Level 4 "ادفع بريال زيادة"
//  Hadeel Awaji
//

import SwiftData
import SwiftUI
import UIKit

struct NextRiyalView: View {
    private let onBack: () -> Void
    private let onFinish: (Int) -> Void
    private let onNextLevel: () -> Void

    @State private var viewModel = NextRiyalViewModel()
    @Query private var voices: [Voice]
    /// بعد آخر جولة تطلع صفحة التحفيز.
    @State private var showsReward = false
    @Namespace private var money
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize

    init(
        onBack: @escaping () -> Void = {},
        onFinish: @escaping (Int) -> Void = { _ in },
        onNextLevel: @escaping () -> Void = {}
    ) {
        self.onBack = onBack
        self.onFinish = onFinish
        self.onNextLevel = onNextLevel
    }

    var body: some View {
        ZStack {
            SceneBackground()

            Group {
                if typeSize.isAccessibilitySize {
                    ScrollView { scrollingLayout } // huge text needs room to grow
                } else {
                    designLayout
                }
            }
            .accessibilityHidden(viewModel.isPopupVisible)

            if viewModel.isPopupVisible {
                OverpaidPopup(
                    title: viewModel.popupTitle,
                    message: viewModel.popupMessage,
                    coinCount: viewModel.target,
                    onRetry: { animated { viewModel.retry() } }
                )
                .transition(.opacity)
            }

            if showsReward {
                GameRewardView(
                    message: "دفعنا بريال زيادة",
                    stars: viewModel.stars,
                    onHome: onBack,
                    onPlayAgain: {
                        viewModel = NextRiyalViewModel()
                        showsReward = false
                        viewModel.voices = voices
                        viewModel.playQuestion()
                    },
                    onNextLevel: onNextLevel
                )
                .transition(.opacity)
            }
        }
        // The popup appears from an async task, so it animates by value.
        .animation(reduceMotion ? nil : .easeOut(duration: 0.25), value: viewModel.isPopupVisible)
        .foregroundStyle(Palette.text)
        .environment(\.layoutDirection, .rightToLeft)
        .environment(\.locale, Locale(identifier: "ar_SA"))
        .sensoryFeedback(.impact(weight: .light), trigger: viewModel.paid)
        .sensoryFeedback(.impact(weight: .light), trigger: viewModel.shakeCount)
        .sensoryFeedback(trigger: viewModel.phase) { _, new in
            new == .correct ? .success : nil // nothing on a mistake
        }
        .onAppear {
            viewModel.voices = voices
            viewModel.playQuestion()
        }
        .onChange(of: voices.count) { viewModel.voices = voices }
        .onDisappear { viewModel.stop() }
    }

    // MARK: - Layouts


    private var designLayout: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let scale = max(0.1, min(1, size.width / 1180, size.height / 820))

            VStack(spacing: 0) {
                header
                    .padding(.horizontal, 24)
                    .padding(.top, 28)

                luluRow
                    .frame(height: 82)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 20)

                paymentArea
                    .padding(.leading, 70) // the product sits above the wallet title
                    .padding(.trailing, 24)
                    .frame(maxHeight: .infinity)
                    .zIndex(1) // cards and flying coins stay above the purple wave

                bottomArea
                    .frame(height: 278, alignment: .top)
                    .background { WaveBackground().padding(.top, -30) }
            }
            .frame(width: size.width / scale, height: size.height / scale)
            .scaleEffect(scale)
            .frame(width: size.width, height: size.height)
        }
        .ignoresSafeArea()
    }

    private var scrollingLayout: some View {
        VStack(spacing: 24) {
            Group {
                header
                luluRow
                paymentArea
            }
            .padding(.horizontal, 24)

            bottomArea
                .padding(.bottom, 40)
                .background { WaveBackground().padding(.top, -30) }
        }
        .padding(.top, 12)
    }

    // MARK: - Sections

    private var header: some View {
        HeaderBar(
            round: viewModel.roundIndex + 1,
            roundCount: viewModel.rounds.count,
            onBack: onBack,
            onSpeak: { viewModel.repeatLine() },
            onHelp: { viewModel.showHint() }
        )
    }

    private var luluRow: some View {
        AdaptiveRow(spacing: 16) {
            LuluBubble(text: viewModel.luluLine)
                .layoutPriority(1) // takes its full width before the spacer
            Spacer(minLength: 0)
            // Both share one place: first a helper, then the good news.
            if viewModel.phase == .correct {
                SuccessPill(text: viewModel.successText)
                    .transition(.opacity)
            } else {
                HalalaButton { viewModel.tapHalalas() }
                    .transition(.opacity)
            }
        }
    }

    private var paymentArea: some View {
        AdaptiveRow(spacing: 26) {
            ProductCard(round: viewModel.round)
            TrayCard(
                viewModel: viewModel,
                money: money,
                onTakeBack: { position in animated { viewModel.takeBack(at: position) } },
                onAdd: { viewModel.showHint() }
            )
        }
    }

    private var bottomArea: some View {
        ZStack(alignment: .top) {
            if viewModel.phase == .correct {
                Button {
                    animated {
                        viewModel.next {
                            showsReward = true
                            onFinish(viewModel.stars)
                        }
                    }
                } label: {
                    HStack(spacing: 12) {
                        Text("التالي")
                        Image(systemName: "chevron.left")
                            // Always points left, whatever the language direction.
                            .environment(\.layoutDirection, .leftToRight)
                    }
                    .font(.title.weight(.medium))
                    .foregroundStyle(Palette.button)
                    .frame(minWidth: 400, minHeight: 84)
                }
                .buttonStyle(RaisedButtonStyle(edge: Palette.lilac, depth: 7, radius: 24))
                .padding(.top, 122)
            } else {
                WalletBar(viewModel: viewModel, money: money) { riyal in
                    animated { viewModel.tapWallet(riyal) }
                }
                .padding(.top, 64)
                .padding(.leading, 64)
                .padding(.trailing, 38)
            }
        }
        .frame(maxWidth: .infinity)
    }

    /// One place that respects Reduce Motion for every tap.
    private func animated(_ change: () -> Void) {
        withAnimation(reduceMotion ? nil : .spring(duration: 0.5, bounce: 0.2), change)
    }
}

// MARK: - Header

private struct HeaderBar: View {
    /// Starts at 1.
    let round: Int
    let roundCount: Int
    let onBack: () -> Void
    let onSpeak: () -> Void
    let onHelp: () -> Void

    var body: some View {
        AdaptiveRow(spacing: 0) {
            // Equal flexible sides keep the title in the center.
            Button(action: onBack) {
                // "backward" flips by itself in RTL.
                Label("رجوع", systemImage: "chevron.backward")
                    .font(.title3.weight(.medium))
                    .foregroundStyle(Palette.button)
                    .frame(minWidth: 140, minHeight: 52)
            }
            .buttonStyle(RaisedButtonStyle())
            .frame(maxWidth: .infinity, alignment: .leading)

            AdaptiveRow(spacing: 22) {
                Text(Level.title(order: 4))
                    .font(.title2)
                    .accessibilityAddTraits(.isHeader)
                RoundDashes(current: round, total: roundCount)
            }
            .padding(.horizontal, 24)
            .frame(minWidth: 420, minHeight: 60)
            .background { RaisedCard(radius: 30) }

            HStack(spacing: 0) {
                iconButton("speaker.wave.2", label: "أعد الكلام", action: onSpeak)
                iconButton("questionmark.circle", label: "مساعدة", action: onHelp)
            }
            .padding(.trailing, -6) // the tap area is wider than the 52 pt circle
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }

    private func iconButton(
        _ symbol: String, label: String, action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.title3.weight(.semibold))
                .foregroundStyle(Palette.button)
                // Keeps the two icons as drawn in the design (not mirrored).
                .environment(\.layoutDirection, .leftToRight)
                .environment(\.locale, Locale(identifier: "en"))
                .frame(width: 52, height: 52)
        }
        .buttonStyle(RaisedButtonStyle())
        .accessibilityLabel(label)
    }
}

/// The current round out of all the rounds, like the other levels.
private struct RoundDashes: View {
    let current: Int
    let total: Int

    var body: some View {
        HStack(spacing: 7) {
            ForEach(1...total, id: \.self) { round in
                Capsule()
                    .fill(round <= current ? Palette.button : Palette.lightLilac)
                    .frame(width: 26, height: 9)
            }
        }
        .accessibilityElement()
        .accessibilityLabel("السؤال \(NextRiyal.arabic(current)) من \(NextRiyal.arabic(total))")
    }
}

// MARK: - Lulu row

private struct LuluBubble: View {
    let text: String
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(spacing: 24) {
            LuluAvatar(size: 66)
            Text(text)
                .font(.title)
                .minimumScaleFactor(0.6)
            Spacer(minLength: 0)
        }
        .padding(.leading, 8)
        .padding(.trailing, 24)
        .padding(.vertical, 8)
        // A fixed width: the bubble doesn't change size with every line.
        .frame(maxWidth: typeSize.isAccessibilitySize ? .infinity : 456, minHeight: 82)
        .background { RaisedCard(radius: 41) }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("لولو تقول: \(text)")
    }
}

private struct LuluAvatar: View {
    let size: CGFloat

    var body: some View {
        LuluFace().frame(width: size, height: size)
    }
}

/// Explains the ".5" in the price. Why here and not in the wallet: with a
/// 50-halala coin the learner could pay 2.5 exactly, and miss the lesson.
private struct HalalaButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                HalalaImage().frame(width: 46, height: 46)
                Text("٥٠ هللة = نص ريال").font(.title2)
            }
            .padding(.horizontal, 16)
            .frame(minWidth: 330, minHeight: 64)
        }
        .buttonStyle(RaisedButtonStyle())
        .accessibilityLabel("خمسين هللة")
        .accessibilityHint("اضغط عشان تعرف كم تساوي")
    }
}

private struct SuccessPill: View {
    let text: String

    var body: some View {
        // Color + icon + text: the meaning never depends on color alone.
        Label(text, systemImage: "checkmark")
            .font(.title2.weight(.medium))
            .foregroundStyle(Palette.greenText)
            .padding(.horizontal, 16)
            .frame(minWidth: 330, minHeight: 64)
            .background {
                Capsule().fill(Palette.card)
                Capsule().fill(Palette.green.opacity(0.18))
                Capsule().strokeBorder(Palette.green, lineWidth: 4)
            }
    }
}

// MARK: - Product

private struct ProductCard: View {
    let round: NextRiyal.Round

    var body: some View {
        VStack(spacing: 16) {
            AssetImage(name: round.productImageName) {
                Image(systemName: "bag.fill")
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(Palette.focus)
                    .padding(24)
            }
            .frame(width: 180, height: 210)
            .background(alignment: .bottom) {
                Ellipse()
                    .fill(Palette.lilac.opacity(0.65))
                    .frame(width: 300, height: 60)
                    .offset(y: 27)
            }
            .accessibilityLabel(round.productName)

            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text(round.priceText).font(.largeTitle.weight(.medium))
                Text("ريال").font(.title2)
            }
            .frame(minWidth: 256, minHeight: 76)
            .background {
                RoundedRectangle(cornerRadius: 18).fill(Palette.card)
                RoundedRectangle(cornerRadius: 18).strokeBorder(Palette.focus, lineWidth: 5)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("السعر \(round.pricePhrase)")
        }
        .frame(minWidth: 300)
        .frame(maxHeight: .infinity, alignment: .bottom)
    }
}

// MARK: - Tray

private struct TrayCard: View {
    let viewModel: NextRiyalViewModel
    let money: Namespace.ID
    let onTakeBack: (Int) -> Void
    let onAdd: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Text("الفلوس هنا")
                .font(.title2)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 8)
                .accessibilityAddTraits(.isHeader)

            Spacer(minLength: 12)

            // Only the money that was paid, then one place for more.
            // No row of empty places: their number would give the answer away.
            HStack(spacing: 20) {
                ForEach(Array(viewModel.paid.enumerated()), id: \.element.id) { position, piece in
                    PaidMoney(
                        piece: piece,
                        isCorrect: viewModel.phase == .correct,
                        money: money,
                        action: { onTakeBack(position) }
                    )
                }
                if viewModel.canAddMore {
                    AddPlace(action: onAdd)
                }
            }
            .frame(maxWidth: .infinity)

            Spacer(minLength: 12)

            EnoughBar(viewModel: viewModel)
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 22)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { RaisedCard(radius: 28) }
    }
}

private struct PaidMoney: View {
    let piece: NextRiyal.Piece
    let isCorrect: Bool
    let money: Namespace.ID
    let action: () -> Void

    private let shape = RoundedRectangle(cornerRadius: 24)

    var body: some View {
        Button(action: action) {
            ZStack {
                shape.fill(isGood ? Palette.green.opacity(0.18) : Palette.background)
                // An extra note is neutral: not green, and never red.
                shape.strokeBorder(isGood ? Palette.green : Palette.focus, lineWidth: 5)

                MoneyImage(riyal: piece.riyal)
                    // Same id as in the wallet, so SwiftUI flies it between them.
                    // It must come before `.frame` to animate the size as well.
                    .matchedGeometryEffect(id: piece.id, in: money)
                    .frame(maxWidth: piece.riyal == .one ? 100 : 160, maxHeight: 100)
                    .padding(8)
                    .id(piece.id)
            }
            .frame(minWidth: 64, maxWidth: 190)
            .frame(height: 140)
            .overlay(alignment: .topLeading) {
                if isCorrect {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title)
                        .foregroundStyle(Palette.card, Palette.greenText)
                        .padding(10)
                        .transition(.opacity)
                }
            }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isCorrect ? "\(piece.riyal.label)، صح" : piece.riyal.label)
        .accessibilityHint(isCorrect ? "" : "اضغط عشان ترجعه للمحفظة")
    }

    /// Green for a coin, and for any money once the answer is correct
    /// (in the 4.5 round a 5-riyal note is the right answer).
    private var isGood: Bool { piece.riyal == .one || isCorrect }
}

/// The place where the next money goes. Tapping it shows which coin to take.
private struct AddPlace: View {
    let action: () -> Void

    private let shape = RoundedRectangle(cornerRadius: 24)

    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(.largeTitle.weight(.semibold))
                .foregroundStyle(Palette.focus)
                .frame(minWidth: 64, maxWidth: 140)
                .frame(height: 140)
                .background { shape.fill(Palette.background) }
                .overlay {
                    shape.strokeBorder(Palette.focus, style: StrokeStyle(lineWidth: 5, dash: [10, 7]))
                }
                .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("مكان للفلوس")
        .accessibilityHint("اضغط للمساعدة")
    }
}

/// "Is it enough?" The gold mark is the price: the fill has to pass it.
/// Why a bar: "half a riyal is missing" is hard to say, but easy to see.
private struct EnoughBar: View {
    let viewModel: NextRiyalViewModel

    private let markWidth: CGFloat = 110
    private let barHeight: CGFloat = 26

    var body: some View {
        let round = viewModel.round
        // The bar ends one riyal after the answer, so the price is never at the edge.
        let end = round.target + 1

        VStack(spacing: 10) {
            GeometryReader { proxy in
                let width = proxy.size.width
                let pointsPerHalala = width / CGFloat(end * 100)

                // `.leading` and leading padding flip by themselves in Arabic,
                // so the bar fills from the right like the text.
                ZStack(alignment: .bottomLeading) {
                    Capsule()
                        .fill(Palette.background)
                        .frame(height: barHeight)

                    Capsule()
                        .fill(viewModel.isEnough ? Palette.green : Palette.focus)
                        .frame(
                            width: min(CGFloat(viewModel.paidTotal * 100) * pointsPerHalala, width),
                            height: barHeight
                        )

                    // One small line for each riyal, so the steps can be counted.
                    ForEach(1..<end, id: \.self) { riyal in
                        Capsule()
                            .fill(Palette.card)
                            .frame(width: 3, height: 12)
                            .padding(.leading, CGFloat(riyal * 100) * pointsPerHalala - 1.5)
                            .padding(.bottom, (barHeight - 12) / 2)
                    }

                    VStack(spacing: 4) {
                        Text("السعر \(round.priceText)")
                            .font(.headline)
                            .minimumScaleFactor(0.6)
                            .lineLimit(1)
                        Capsule()
                            .fill(Palette.gold)
                            .frame(width: 6, height: barHeight + 14)
                    }
                    .frame(width: markWidth)
                    .padding(.leading, max(0, CGFloat(round.priceInHalalas) * pointsPerHalala - markWidth / 2))
                    .padding(.bottom, -7)
                }
                .frame(maxHeight: .infinity, alignment: .bottom)
            }
            .frame(height: 76)

            // Color + icon + text, so the meaning never depends on color alone.
            Label(viewModel.enoughText, systemImage: viewModel.isEnough ? "checkmark.circle.fill" : "hourglass")
                .font(.title2)
                .foregroundStyle(viewModel.isEnough ? Palette.greenText : Palette.text)
                .opacity(viewModel.paidTotal == 0 ? 0 : 1) // keeps its place, no jump
        }
        .animation(.easeOut(duration: 0.3), value: viewModel.paidTotal)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
    }

    private var accessibilityText: String {
        let price = "السعر \(viewModel.round.pricePhrase)"
        guard viewModel.paidTotal > 0 else { return "\(price). ما دفعنا شي" }
        return "\(price). دفعنا \(NextRiyal.riyals(viewModel.paidTotal)). \(viewModel.enoughText)"
    }
}

// MARK: - Wallet

private struct WalletBar: View {
    let viewModel: NextRiyalViewModel
    let money: Namespace.ID
    let onTap: (NextRiyal.Riyal) -> Void

    var body: some View {
        AdaptiveRow(spacing: 26, alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text("محفظتي").font(.title.weight(.medium))
                Text("اضغط على الفلوس").font(.title3)
            }
            .foregroundStyle(Palette.card) // white, because the wave is dark
            .padding(.top, -8)
            .accessibilityElement(children: .combine)

            Spacer(minLength: 0)

            ForEach(viewModel.wallet, id: \.riyal) { piece in
                WalletCard(
                    piece: piece,
                    isHinted: piece.riyal == .one && viewModel.isHintVisible,
                    shakeCount: piece.riyal == .one ? viewModel.shakeCount : 0,
                    money: money,
                    action: { onTap(piece.riyal) }
                )
                .disabled(viewModel.isLocked(piece.riyal))
                .opacity(viewModel.isLocked(piece.riyal) ? 0.42 : 1)
            }
        }
    }
}

private struct WalletCard: View {
    let piece: NextRiyal.Piece
    let isHinted: Bool
    let shakeCount: Int
    let money: Namespace.ID
    let action: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var isCoin: Bool { piece.riyal == .one }

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                MoneyImage(riyal: piece.riyal)
                    .matchedGeometryEffect(id: piece.id, in: money)
                    .frame(width: isCoin ? 104 : 226, height: 108)
                    .id(piece.id) // a new id means a new copy fades in
                Text(piece.riyal.label)
                    .font(.title3)
                    .minimumScaleFactor(0.6)
            }
            .frame(width: isCoin ? 150 : 280)
            .frame(minHeight: 170)
        }
        .buttonStyle(RaisedButtonStyle(edge: Palette.lilac, depth: 7, radius: 24))
        .overlay {
            if isHinted {
                RoundedRectangle(cornerRadius: 24).strokeBorder(Palette.gold, lineWidth: 6)
            }
        }
        // With Reduce Motion the trigger never changes: a glow replaces the shake.
        .shadow(color: isHinted && reduceMotion ? Palette.gold : .clear, radius: 12)
        .keyframeAnimator(
            initialValue: CGFloat.zero, trigger: reduceMotion ? 0 : shakeCount
        ) { view, x in
            view.offset(x: x)
        } keyframes: { _ in
            KeyframeTrack {
                CubicKeyframe(-6, duration: 0.12)
                CubicKeyframe(6, duration: 0.16)
                CubicKeyframe(-4, duration: 0.16)
                CubicKeyframe(0, duration: 0.16)
            }
        }
        .accessibilityLabel(piece.riyal.label)
        .accessibilityHint("اضغط عشان تدفع")
    }
}

// MARK: - Overpaid popup

private struct OverpaidPopup: View {
    let title: String
    let message: String
    let coinCount: Int
    let onRetry: () -> Void

    @AccessibilityFocusState private var isTitleFocused: Bool

    var body: some View {
        ZStack {
            // Covers the screen and also blocks taps on what is behind it.
            Palette.button.opacity(0.78).ignoresSafeArea()

            ViewThatFits(in: .vertical) {
                card
                ScrollView { card } // for very large text
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
        .accessibilityAction(.escape, onRetry)
        .task {
            // VoiceOver can only focus a view that is already on screen.
            try? await Task.sleep(for: .milliseconds(100))
            isTitleFocused = true
        }
    }

    private var card: some View {
        VStack(spacing: 25) {
            Text(title)
                .font(.largeTitle)
                .accessibilityAddTraits(.isHeader)
                .accessibilityFocused($isTitleFocused)
                .padding(.bottom, 20)

            HStack(spacing: 16) {
                ForEach(0..<coinCount, id: \.self) { _ in
                    MoneyImage(riyal: .one).frame(width: 110, height: 110)
                }
            }
            .accessibilityHidden(true) // the message below says the same

            Text(message)
                .font(.title3)
                .foregroundStyle(Palette.text.opacity(0.75))

            Button(action: onRetry) {
                // Right to left: the word first, then the icon on its left.
                HStack(spacing: 12) {
                    Text("نجرب")
                    Image(systemName: "arrow.clockwise")
                        .accessibilityHidden(true)
                }
                    .font(.title2.weight(.medium))
                    .foregroundStyle(Palette.textOnGold)
                    .frame(minWidth: 340, minHeight: 76)
            }
            .buttonStyle(RaisedButtonStyle(fill: Palette.gold, edge: Palette.goldEdge, depth: 6, radius: 26))
        }
        .multilineTextAlignment(.center)
        .padding(.top, 122)
        .padding(.bottom, 36)
        .frame(width: 600)
        .background { RaisedCard(edge: Palette.lilac, depth: 8, radius: 36) }
        .overlay(alignment: .top) {
            LuluAvatar(size: 142)
                .padding(8)
                .background(Palette.card, in: .circle)
                .offset(y: -50)
        }
        .padding(.top, 50) // room for the avatar above the card
        .padding(.bottom, 8)
    }
}

// MARK: - Shared pieces

/// A row that becomes a column at accessibility text sizes.
private struct AdaptiveRow<Content: View>: View {
    var spacing: CGFloat
    var alignment: VerticalAlignment = .center
    @ViewBuilder var content: Content
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: max(spacing, 12)))
            : AnyLayout(HStackLayout(alignment: alignment, spacing: spacing))
        layout { content }
    }
}

/// The design's card: a flat face on a thin colored edge.
private struct RaisedCard: View {
    var fill = Palette.card
    var edge = Palette.softEdge
    var depth: CGFloat = 4
    var radius: CGFloat

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: radius)
        ZStack {
            // The face color under the see-through edge keeps the edge the same
            // color on any background.
            shape.fill(fill).offset(y: depth)
            shape.fill(edge).offset(y: depth)
            shape.fill(fill)
        }
    }
}

/// The same look for buttons. The face sinks onto its edge when pressed.
private struct RaisedButtonStyle: ButtonStyle {
    var fill = Palette.card
    var edge = Palette.softEdge
    var depth: CGFloat = 4
    var radius: CGFloat = 32

    func makeBody(configuration: Configuration) -> some View {
        let sink = configuration.isPressed ? depth - 1 : 0
        configuration.label
            .background { RaisedCard(fill: fill, edge: edge, depth: depth - sink, radius: radius) }
            .offset(y: sink)
            // 64 pt is the minimum tap area, even around the 52 pt circles.
            .frame(minWidth: 64, minHeight: 64)
            .contentShape(Rectangle())
    }
}

private struct MoneyImage: View {
    let riyal: NextRiyal.Riyal

    var body: some View {
        AssetImage(name: riyal.imageName) {
            MoneyPlaceholder(
                text: NextRiyal.arabic(riyal.rawValue),
                color: riyal == .one ? Palette.gold : Palette.lightLilac,
                isCoin: riyal == .one
            )
        }
    }
}

private struct HalalaImage: View {
    var body: some View {
        AssetImage(name: "sar_half") {
            MoneyPlaceholder(text: "٥٠", color: Palette.lightLilac, isCoin: true)
        }
    }
}

private struct MoneyPlaceholder: View {
    let text: String
    let color: Color
    let isCoin: Bool

    var body: some View {
        (isCoin ? AnyShape(Circle()) : AnyShape(RoundedRectangle(cornerRadius: 8)))
            .fill(color)
            .overlay {
                Text(text)
                    .font(.title.bold())
                    .minimumScaleFactor(0.3)
                    .foregroundStyle(Palette.textOnGold)
                    .padding(4)
            }
            .aspectRatio(isCoin ? 1 : 2.1, contentMode: .fit)
    }
}

/// Shows the asset, or a placeholder while the image is still missing.
private struct AssetImage<Placeholder: View>: View {
    let name: String
    @ViewBuilder var placeholder: Placeholder

    var body: some View {
        if UIImage(named: name) != nil {
            Image(name).resizable().scaledToFit()
        } else {
            placeholder
        }
    }
}

// MARK: - Background

private struct SceneBackground: View {
    var body: some View {
        ZStack {
            Palette.card
            Palette.lightLilac.opacity(0.78)
            Canvas { context, size in
                for index in 1..<10 {
                    let x = size.width * CGFloat(index) / 10
                    let stripe = CGRect(x: x - 1.5, y: 0, width: 3, height: size.height)
                    context.fill(Path(stripe), with: .color(Palette.lightLilac))
                }
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

private struct WaveBackground: View {
    var body: some View {
        ZStack {
            Wave().fill(Palette.focus).offset(y: -18)
            Wave().fill(Palette.button)
        }
        .accessibilityHidden(true)
    }
}

/// Points were measured on the design. `x` goes from 0 (leading) to 1 (trailing):
/// SwiftUI mirrors shapes in RTL, so leading is the right side of the screen.
private struct Wave: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        let points: [(x: CGFloat, y: CGFloat)] = [
            (0, 26), (0.07, 21), (0.48, 67), (0.81, 43), (1, 68)
        ]
        var path = Path()
        var last = CGPoint(x: rect.minX, y: rect.minY + points[0].y)
        path.move(to: last)
        for point in points.dropFirst() {
            let next = CGPoint(
                x: rect.minX + rect.width * point.x, y: rect.minY + point.y
            )
            // Handles at the middle, level with each end, make one smooth curve.
            let middle = (last.x + next.x) / 2
            path.addCurve(
                to: next,
                control1: CGPoint(x: middle, y: last.y),
                control2: CGPoint(x: middle, y: next.y)
            )
            last = next
        }
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

/// Asset names in one place, so a typo can only happen once.
private enum Palette {
    static let background = Color("BackgroundColor")
    static let button = Color("ButtonColor")
    static let card = Color("CardColor")
    static let text = Color("TextColor")
    static let focus = Color("FocusColor")
    static let lilac = Color("LilacColor")
    static let lightLilac = Color("LightLilacColor")
    static let gold = Color("GoldColor")
    static let textOnGold = Color("TextOnGoldColor")
    static let green = Color("GreenColor")
    static let greenText = Color("GreenTextColor")

    // Two edge colors in the design are not in Assets (#CBBBE0, #A07B2A).
    // They are made from the team's colors, so no asset has to change.
    static let softEdge = Color("LilacColor").opacity(0.6)
    static let goldEdge = Color("TextOnGoldColor").opacity(0.3)
}

// MARK: - Previews

#Preview("Landscape", traits: .landscapeLeft) {
    NextRiyalView()
        .modelContainer(for: [Level.self, Voice.self], inMemory: true)
}

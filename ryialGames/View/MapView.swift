import SwiftUI
import SwiftData

struct MapView: View {

    @State private var viewModel = ViewModel()
    @State private var showCountGame = false
    @State private var showComingSoon = false
    @State private var showLevel2 = false
    @State private var showLevel3 = false
    @State private var showLevel4 = false
    @State private var showLevel5 = false
    @State private var showWallet = false

    /// المستوى اللي ينفتح بعد ما تتقفل اللعبة الحالية.
    @State private var nextOrder: Int?
    @Query private var voices: [Voice]

    @Query(sort: \Level.order) private var levels: [Level]
    @Environment(\.modelContext) private var context
    @AppStorage("avatarCharacter") private var character: AvatarCharacter = .boy
    @ObservedObject private var avatarStore = AvatarStore.shared

    // أماكن المراحل كنسبة من عرض وارتفاع الشاشة (مأخوذة من السكتش)
    private let spots: [CGPoint] = [
        CGPoint(x: 0.682, y: 0.643),
        CGPoint(x: 0.546, y: 0.700),
        CGPoint(x: 0.411, y: 0.643),
        CGPoint(x: 0.275, y: 0.700),
        CGPoint(x: 0.140, y: 0.643)
    ]

    // تظهر المستويات الخمسة دايماً، حتى لو البيانات ما تحمّلت
    private var titles: [String] {
        let defaults = ["١. عدّ معي", "٢. اعرف الريال", "٣. أغلى أو أرخص؟", "٤. ادفع بريال زيادة", "٥. السلة"]
        return defaults.enumerated().map { index, title in
            levels.first { $0.order == index + 1 }?.title ?? title
        }
    }

    // نص الفقاعة حسب المرحلة (من ١ إلى ٥)
    private let bubbleTexts = [
        "يلا نعدّ مع بعض!",
        "يلا نتعرف على الريال!",
        "أيهم أغلى؟",
        "يلا نجهّز فلوسنا!",
        "يلا نعبّي السلة!"
    ]

    private var bubbleText: String {
        if (1...5).allSatisfy({ viewModel.state(of: $0) == .done }) { return "خلصنا كلها!" }
        return bubbleTexts[min(max(viewModel.selectedOrder - 1, 0), bubbleTexts.count - 1)]
    }

    private var isGameOpen: Bool {
        viewModel.showSettings || showCountGame || showComingSoon || showLevel2 || showLevel3
            || showLevel4 || showLevel5 || showWallet
    }

    private func speak() {
        let allDone = (1...5).allSatisfy { viewModel.state(of: $0) == .done }
        guard !allDone else { return }   // ما فيه صوت لـ "خلصنا كلها"

        let level = viewModel.selectedOrder
        var key = "lvl\(level)_intro"
        if level == 1 {
            key += character == .girl ? "_girl" : "_boy"
        }
        VoicePlayer.shared.play(key: key, context: context)
    }

    var body: some View {
        levelButtons
            .background {
                Image(character == .girl ? "bank" : "Bankboy")
                    .resizable()
                    .scaledToFill()
            }
            .overlay(alignment: .bottom) { missionCard }
            .overlay { characterLayer }
            .overlay(alignment: .top) { topBar }
            .ignoresSafeArea()
            .onAppear {
                do {
                    try DataSeeder.seed(context)
                    try DataSeeder.seedVoices(context)
                } catch {
                    print("❌ خطأ في إضافة البيانات:", error)
                }
                print("الأصوات:", (try? context.fetchCount(FetchDescriptor<Voice>())) ?? -1)
                speak()
            }
            .onChange(of: voices.count) { speak() }
            .onChange(of: isGameOpen) { _, open in
                if open { VoicePlayer.shared.stop() }
            }
            .fullScreenCover(isPresented: $viewModel.showSettings, onDismiss: {
                viewModel = ViewModel()
                viewModel.loadStars(context: context)
                speak()
            }) {
                PinView()
            }
            .fullScreenCover(isPresented: $showCountGame, onDismiss: {
                viewModel = ViewModel()
                viewModel.loadStars(context: context)

                if nextOrder == nil { speak() }
                openNext()
            }) {
                CountGameView(onCompleted: { viewModel.finishLevel(1, stars: $0, context: context) }, onNextLevel: { nextOrder = 2 })
            }
            .fullScreenCover(isPresented: $showComingSoon, onDismiss: speak) {
                ComingSoonView()
            }
            .fullScreenCover(isPresented: $showLevel2, onDismiss: {
                if nextOrder == nil { speak() }
                openNext()
            }) {
                RiyalGameView(onBack: { showLevel2 = false },
                              onCompleted: { viewModel.finishLevel(2, stars: $0, context: context) },
                              onNextLevel: {
                                  nextOrder = 3
                                  showLevel2 = false
                              })
            }
            .fullScreenCover(isPresented: $showLevel3, onDismiss: {
                if nextOrder == nil { speak() }
                openNext()
            }) {
                PayMoreView(onBack: { showLevel3 = false },
                            onCompleted: { viewModel.finishLevel(3, stars: $0, context: context) },
                            onNextLevel: {
                                nextOrder = 4
                                showLevel3 = false
                            })
            }
            .fullScreenCover(isPresented: $showLevel4, onDismiss: {
                if nextOrder == nil { speak() }
                openNext()
            }) {
                NextRiyalView(onBack: { showLevel4 = false },
                              onFinish: { viewModel.finishLevel(4, stars: $0, context: context) },
                              onNextLevel: {
                                  nextOrder = 5
                                  showLevel4 = false
                              })
            }
            .fullScreenCover(isPresented: $showLevel5, onDismiss: speak) {
                Level5(onExit: { showLevel5 = false }, onCompleted: { viewModel.finishLevel(5, stars: $0, context: context) })
            }
            .fullScreenCover(isPresented: $showWallet, onDismiss: speak) {
                WalletScreen(onBack: { showWallet = false })
            }
    }

    /// يفتح لعبة المستوى. كل لعبة جديدة تنضاف هنا بس.
    private func open(_ order: Int) {
        switch order {
        case 1: showCountGame = true
        case 2: showLevel2 = true
        case 3: showLevel3 = true
        case 4: showLevel4 = true
        case 5: showLevel5 = true
        default: showComingSoon = true
        }
    }

    private func openNext() {
        guard let order = nextOrder else { return }
        nextOrder = nil
        viewModel.select(order)
        open(order)
    }

    private var characterLayer: some View {
        GeometryReader { screen in
            let w = screen.size.width
            let h = screen.size.height

            // الشخصية: أسفلها على حافة الشاشة
            AvatarView(character: character, photo: avatarStore.photo)
                .frame(width: w * 0.22, height: h * 0.45, alignment: .bottom)
                .position(x: w * 0.876, y: h * 0.775)

            // فقاعة الكلام
            Text(bubbleText)
                .font(.system(size: 24))
                .minimumScaleFactor(0.6)
                .lineLimit(1)
                .foregroundStyle(Color.text)
                .frame(width: w * 0.26, height: h * 0.1)
                .background {
                    RoundedRectangle(cornerRadius: 24)
                        .fill(Color.card)
                        .shadow(color: Color.lilac, radius: 0, y: 6)
                }
                .overlay(alignment: .bottom) {
                    Image(systemName: "arrowtriangle.down.fill")
                        .font(.system(size: 30))
                        .foregroundStyle(Color.card)
                        .offset(x: w * 0.03, y: 24)
                }
                .position(x: w * 0.845, y: h * 0.46)
        }
        .environment(\.layoutDirection, .leftToRight)
        .allowsHitTesting(false)
    }

    private var levelButtons: some View {
        GeometryReader { screen in
            ForEach(Array(titles.enumerated()), id: \.offset) { index, title in
                let state = viewModel.state(of: index + 1)
                let isDone: Bool = state == .done
                let isCurrent: Bool = state == .current
                // كل مستوى ينفتح بعد ما يخلص اللي قبله. للتجربة نحط true بدل state != .locked.
                let isOpen: Bool = state != .locked
                let x: CGFloat = screen.size.width * spots[index].x
                let y: CGFloat = screen.size.height * spots[index].y
                let size: CGFloat = isCurrent ? 102 : 82
                let ringWidth: CGFloat = isCurrent ? 8 : 6
                let iconColor: Color = isDone ? Color.greenText : Color.button
                let fillColor: Color = isDone ? Color("GreenColor").mix(with: .white, by: 0.85) : isCurrent ? Color.card : Color.lightLilac
                let ringColor: Color = isDone ? Color("GreenColor") : isCurrent ? Color.gold : Color.lilac
                let badgeIcon: String = isDone ? "checkmark" : "lock"
                let badgeFill: Color = isDone ? Color.greenText : Color.white
                let badgeColor: Color = isDone ? Color.white : Color.button

                Button {
                    viewModel.select(index + 1)
                    open(index + 1)
                } label: {
                    Image(systemName: viewModel.icons[index])
                        .font(.system(size: isCurrent ? 44 : 32))
                        .foregroundStyle(iconColor)
                        .frame(width: size, height: size)
                        .background(fillColor, in: Circle())
                        .overlay(Circle().stroke(ringColor, lineWidth: ringWidth))
                        .compositingGroup()
                        .shadow(color: .black.opacity(0.25), radius: 0, y: 5)
                        .overlay(alignment: .topTrailing) {
                            if !isCurrent {
                                Image(systemName: badgeIcon)
                                    .font(.system(size: 15, weight: .bold))
                                    .foregroundStyle(badgeColor)
                                    .frame(width: 32, height: 32)
                                    .background(badgeFill, in: Circle())
                                    .overlay(Circle().stroke(Color.button, lineWidth: 2))
                                    .offset(x: 6, y: -6)
                            }
                        }
                }
                .allowsHitTesting(isOpen)
                .overlay(alignment: .bottom) {
                    Text(title)
                        .font(.system(size: 18))
                        .foregroundStyle(.white)
                        .fixedSize()
                        .offset(y: 34)
                }
                .position(x: x, y: y)
            }
        }
    }

    @ViewBuilder
    private var missionCard: some View {
        if titles.indices.contains(viewModel.selectedOrder - 1) {
            HStack(spacing: 24) {
                Button {
                    open(viewModel.selectedOrder)
                } label: {
                    HStack(spacing: 14) {
                        Text("يلا نبدأ")
                        Image(systemName: "play.fill")
                    }
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 206, height: 74)
                    .background(.button, in: RoundedRectangle(cornerRadius: 16))
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text("مهمتك الآن")
                        .font(.system(size: 16))
                        .foregroundStyle(.gray)
                    Text(viewModel.shortTitle(titles[viewModel.selectedOrder - 1]))
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(Color.text)
                }

                Image(viewModel.images[viewModel.selectedOrder - 1])
                    .resizable()
                    .scaledToFit()
                    .frame(width: 106, height: 80)
            }
            .padding(.leading, 16)
            .padding(.trailing, 24)
            .frame(width: 614, height: 106)
            .background {
                RoundedRectangle(cornerRadius: 26)
                    .fill(Color.card)
                    .shadow(color: Color.lilac, radius: 0, y: 6)
            }
            .offset(x: -22)
            .padding(.bottom, 30)
            .environment(\.layoutDirection, .leftToRight)
        }
    }

    private var topBar: some View {
        HStack(spacing: 12) {
            Button {
                viewModel.showSettings = true
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .frame(width: 52, height: 52)
                    .background(.white, in: Circle())
            }

            Button {
                speak()
            } label: {
                Image(systemName: "speaker.wave.2")
                    .frame(width: 52, height: 52)
                    .background(.white, in: Circle())
            }

            HStack(spacing: 12) {
                Text(viewModel.starsText)
                    .onAppear { viewModel.loadStars(context: context) }
                Image(systemName: "star.fill")
                    .foregroundStyle(.gold)
            }
            .frame(width: 116, height: 52)
            .background(.white, in: Capsule())

            Spacer()

            Button {
                showWallet = true
            } label: {
                HStack(spacing: 12) {
                    Text("محفظتي")
                    Image(systemName: "wallet.pass")
                }
                .frame(width: 183, height: 52)
                .background(.white, in: Capsule())
            }

            Image(.logo)
                .resizable()
                .frame(width: 52, height: 52)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .font(.system(size: 22))
        .foregroundStyle(.button)
        .padding(.horizontal, 24)
        .padding(.top, 34)
        .environment(\.layoutDirection, .leftToRight)
    }
}

/// المحفظة كاملة: صفحة الفلوس، ثم السعر، ثم النتيجة «تكفي» أو «ما تكفي».
struct WalletScreen: View {
    let onBack: () -> Void
    @State private var walletViewModel = WalletViewModel()

    var body: some View {
        NavigationStack(path: $walletViewModel.navigationPath) {
            MyWallet(viewModel: walletViewModel, onBack: onBack)
                .navigationDestination(for: WalletStep.self) { step in
                    if step == .result {
                        WalletResultView(viewModel: walletViewModel)
                    } else {
                        PriceEntryView(viewModel: walletViewModel)
                    }
                }
        }
        .environment(\.layoutDirection, .rightToLeft)
    }
}

struct ComingSoonView: View {

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Text("قريباً")
            .font(.system(size: 64, weight: .bold))
            .foregroundStyle(Color.text)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.lightLilac)
            .overlay(alignment: .topLeading) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.title)
                        .foregroundStyle(.button)
                        .frame(width: 72, height: 72)
                        .background(.white, in: Circle())
                }
                .padding(32)
            }
    }
}

#Preview(traits: .landscapeLeft) {
    let container = try! ModelContainer(for: Level.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    let titles = ["١. عدّ معي", "٢. اعرف الريال", "٣. أغلى أو أرخص؟", "٤. ادفع بريال زيادة", "٥. السلة"]

    for (index, title) in titles.enumerated() {
        container.mainContext.insert(Level(title: title, order: index + 1, prompt: ""))
    }

    return MapView()
        .modelContainer(container)
}

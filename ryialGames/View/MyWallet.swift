
import SwiftData
import SwiftUI

struct MyWallet: View {
    var viewModel: WalletViewModel
    var onBack: () -> Void = {}
    @Environment(\.modelContext) private var context
    /// كم مرة انضغط زر المساعدة.
    @State private var helpPresses = 0

    var body: some View {
        ZStack {
            walletBackground

            GeometryReader { geo in
                VStack(spacing: 18) {
                    topBar
                        .padding(.horizontal, 28)
                        .padding(.top, 16)

                    statusRow
                        .padding(.horizontal, 28)

                    Spacer(minLength: 10)

                    walletCard
                        .padding(.horizontal, 28)

                    // مسافة تحافظ على الكرت فوق الموجة البنفسجية بالعرض والطول
                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            nextButton
                        }
                        .padding(.horizontal, 36)
                        .padding(.bottom, 34)
                    }
                    .frame(height: geo.size.height * 0.28)
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }

            if viewModel.showAddMoneyModal {
                addMoneyModal
                    .transition(.opacity)
            }
        }
        .environment(\.layoutDirection, .rightToLeft)
        .onAppear { speak() }
        .onChange(of: viewModel.showAddMoneyModal) { _, isOpen in
            if isOpen { speak() }
        }
        .onChange(of: viewModel.totalBalance) { old, new in
            if new > old, let key = addedVoiceKey { VoicePlayer.shared.play(key: key, context: context) }
        }
        .onDisappear {
            // صوت صفحة السعر يكون بدأ، فما نوقفه
            if VoicePlayer.shared.lastKey != "wallet-how-much" {
                VoicePlayer.shared.stop(ifKeyStartsWith: "wallet-")
            }
        }
    }

    // MARK: - الأصوات

    /// كلام لولو للشاشة الحالية.
    private func speak() {
        let key: String
        if viewModel.showAddMoneyModal {
            key = "wallet-much-we-add"
        } else if viewModel.isEmpty {
            guard viewModel.childCanAdd else { return }   // ما فيه صوت لـ «المحفظة فاضية»
            key = "wallet-add-money"
        } else {
            key = "wallet-q1"
        }
        VoicePlayer.shared.play(key: key, context: context)
    }

    private var addedVoiceKey: String? {
        switch viewModel.lastAdded {
        case .ten: return "wallet-10-riyals"
        case .five: return "wallet-5-riyal"
        case .one: return "wallet-riyal"
        case nil: return nil
        }
    }

    // MARK: - الخلفية المتدرجة بالموجات
    private var walletBackground: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                Color(red: 243/255, green: 238/255, blue: 249/255)

                // موجة فاتحة خلف البطاقة
                Path { path in
                    path.move(to: CGPoint(x: 0, y: h * 0.17))
                    path.addQuadCurve(
                        to: CGPoint(x: w, y: h * 0.13),
                        control: CGPoint(x: w * 0.45, y: h * 0.25)
                    )
                    path.addLine(to: CGPoint(x: w, y: h))
                    path.addLine(to: CGPoint(x: 0, y: h))
                    path.closeSubpath()
                }
                .fill(Color(red: 229/255, green: 218/255, blue: 242/255))

                // حافة الموجة البنفسجية
                Path { path in
                    path.move(to: CGPoint(x: 0, y: h * 0.72))
                    path.addCurve(
                        to: CGPoint(x: w, y: h * 0.71),
                        control1: CGPoint(x: w * 0.3, y: h * 0.78),
                        control2: CGPoint(x: w * 0.7, y: h * 0.65)
                    )
                    path.addLine(to: CGPoint(x: w, y: h))
                    path.addLine(to: CGPoint(x: 0, y: h))
                    path.closeSubpath()
                }
                .fill(Color(red: 118/255, green: 86/255, blue: 158/255))

                // المنطقة البنفسجية الغامقة بالأسفل
                Path { path in
                    path.move(to: CGPoint(x: 0, y: h * 0.75))
                    path.addCurve(
                        to: CGPoint(x: w, y: h * 0.74),
                        control1: CGPoint(x: w * 0.32, y: h * 0.81),
                        control2: CGPoint(x: w * 0.7, y: h * 0.68)
                    )
                    path.addLine(to: CGPoint(x: w, y: h))
                    path.addLine(to: CGPoint(x: 0, y: h))
                    path.closeSubpath()
                }
                .fill(Color(red: 74/255, green: 46/255, blue: 111/255))
            }
        }
        .ignoresSafeArea()
    }

    // MARK: - الشريط العلوي
    private var topBar: some View {
        ZStack {
            Text("محفظتي")
                .font(.system(size: 22, weight: .medium))
                .foregroundStyle(Color(red: 34/255, green: 26/255, blue: 44/255))
                .frame(minWidth: 260, maxWidth: 380)
                .frame(height: 52)
                .background {
                    ZStack {
                        Capsule()
                            .fill(Color(red: 202/255, green: 188/255, blue: 224/255))
                            .offset(y: 3)
                        Capsule()
                            .fill(.white)
                    }
                }

            HStack {
                Button {
                    onBack()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 17, weight: .semibold))
                            .environment(\.layoutDirection, .leftToRight)
                        Text("رجوع")
                            .font(.system(size: 19, weight: .medium))
                    }
                    .foregroundStyle(Color(red: 61/255, green: 41/255, blue: 89/255))
                    .padding(.horizontal, 24)
                    .frame(height: 50)
                    .background {
                        ZStack {
                            Capsule()
                                .fill(Color(red: 202/255, green: 188/255, blue: 224/255))
                                .offset(y: 3)
                            Capsule()
                                .fill(.white)
                        }
                    }
                }
                .buttonStyle(.plain)

                Spacer()

                HStack(spacing: 12) {
                    circleIconButton(systemName: "speaker.wave.2") {
                        speak()
                    }
                    circleIconButton(systemName: "questionmark.circle") {
                        helpPresses += 1
                    }
                }
            }
        }
    }

    private func circleIconButton(systemName: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 20, weight: .medium))
                .foregroundStyle(Color(red: 61/255, green: 41/255, blue: 89/255))
                .frame(width: 50, height: 50)
                .background {
                    ZStack {
                        Circle()
                            .fill(Color(red: 202/255, green: 188/255, blue: 224/255))
                            .offset(y: 3)
                        Circle()
                            .fill(.white)
                    }
                }
        }
        .buttonStyle(.plain)
    }

    // MARK: - فقاعة الشخصية والرصيد
    private var statusRow: some View {
        HStack(spacing: 16) {
            HStack(spacing: 14) {
                guideAvatar
                    .frame(width: 56, height: 56)

                Text(viewModel.walletPromptText)
                    .font(.system(size: 24, weight: .medium))
                    .foregroundStyle(Color(red: 34/255, green: 26/255, blue: 44/255))
                    .padding(.trailing, 22)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .frame(minWidth: 260, alignment: .leading)
            .background {
                ZStack {
                    Capsule()
                        .fill(Color(red: 202/255, green: 188/255, blue: 224/255))
                        .offset(y: 3)
                    Capsule()
                        .fill(.white)
                }
            }

            Spacer()

            HStack(spacing: 12) {
                Image(systemName: "wallet.bifold") // بدّليه بـ "wallet.pass" لو طلع خطأ إصدار
                    .font(.system(size: 26, weight: .medium))
                    .foregroundStyle(Color(red: 74/255, green: 46/255, blue: 111/255))

                Text("\(viewModel.toArabicDigits(viewModel.totalBalance)) ريال")
                    .font(.system(size: 30, weight: .medium))
                    .foregroundStyle(Color(red: 34/255, green: 26/255, blue: 44/255))
            }
            .padding(.horizontal, 34)
            .frame(minWidth: 210, minHeight: 72)
            .background {
                ZStack {
                    Capsule()
                        .fill(Color(red: 202/255, green: 188/255, blue: 224/255))
                        .offset(y: 3)
                    Capsule()
                        .fill(.white)
                }
            }
        }
    }

    // MARK: - بطاقة المحفظة الرئيسية
    private var walletCard: some View {
        HStack(spacing: 18) {
            ForEach(MoneyDenomination.allCases) { denom in
                denominationCard(for: denom)
            }

            // يطلع بس إذا الأهل شغلوا «تعديل المصروف بنفسه»
            if viewModel.childCanAdd {
                addMoneyCard
            }
        }
        .padding(22)
        .frame(maxWidth: .infinity)
        .background {
            ZStack {
                RoundedRectangle(cornerRadius: 30)
                    .fill(Color(red: 202/255, green: 188/255, blue: 224/255))
                    .offset(y: 5)
                RoundedRectangle(cornerRadius: 30)
                    .fill(.white)
            }
        }
    }

    private func denominationCard(for denom: MoneyDenomination) -> some View {
        let count = viewModel.count(for: denom)
        let isHighlighted = viewModel.lastAdded == denom && !viewModel.isEmpty

        return VStack(spacing: 18) {
            Spacer(minLength: 4)

            Image(denom.imageName)
                .resizable()
                .scaledToFit()
                .frame(height: 112)
                .opacity(viewModel.isEmpty ? 0.38 : 1)

            Text(denom.title)
                .font(.system(size: 26, weight: .medium))
                .foregroundStyle(Color(red: 34/255, green: 26/255, blue: 44/255))

            Text("×\(viewModel.toArabicDigits(count))")
                .font(.system(size: 28, weight: .semibold))
                .foregroundStyle(Color(red: 74/255, green: 46/255, blue: 111/255))
                .environment(\.layoutDirection, .leftToRight)
                .frame(minWidth: 96)
                .frame(height: 52)
                .background(.white, in: Capsule())

            Spacer(minLength: 4)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity)
        .frame(minHeight: 260, maxHeight: 320)
        .background(Color(red: 243/255, green: 239/255, blue: 248/255), in: RoundedRectangle(cornerRadius: 24))
        .overlay {
            if isHighlighted {
                RoundedRectangle(cornerRadius: 24)
                    .strokeBorder(Color(red: 204/255, green: 163/255, blue: 78/255), lineWidth: 5)
            }
        }
    }

    private var addMoneyCard: some View {
        Button {
            withAnimation(.spring(duration: 0.25)) {
                viewModel.showAddMoneyModal = true
            }
        } label: {
            VStack(spacing: 18) {
                Circle()
                    .fill(
                        viewModel.isAtLimit
                            ? Color(red: 158/255, green: 146/255, blue: 176/255)
                            : Color(red: 74/255, green: 46/255, blue: 111/255)
                    )
                    .frame(width: 78, height: 78)
                    .overlay {
                        Image(systemName: viewModel.isAtLimit ? "checkmark" : "plus")
                            .font(.system(size: 34, weight: .semibold))
                            .foregroundStyle(.white)
                    }

                Text(viewModel.isAtLimit ? "اكتملت" : "أضف فلوس")
                    .font(.system(size: 24, weight: .medium))
                    .foregroundStyle(Color(red: 34/255, green: 26/255, blue: 44/255))
            }
            .frame(maxWidth: .infinity)
            .frame(minHeight: 260, maxHeight: 320)
            .background(Color(red: 247/255, green: 245/255, blue: 251/255), in: RoundedRectangle(cornerRadius: 24))
            .overlay {
                if viewModel.isEmpty {
                    RoundedRectangle(cornerRadius: 24)
                        .strokeBorder(Color(red: 204/255, green: 163/255, blue: 78/255), lineWidth: 5)
                } else if !viewModel.isAtLimit {
                    RoundedRectangle(cornerRadius: 24)
                        .strokeBorder(
                            Color(red: 120/255, green: 86/255, blue: 160/255),
                            style: StrokeStyle(lineWidth: 4, dash: [10, 8])
                        )
                }
            }
        }
        .opacity(viewModel.isAtLimit ? 0.6 : 1)
        .disabled(viewModel.isAtLimit)
        .buttonStyle(.plain)
        .helpHint(helpPresses, isTarget: viewModel.isEmpty, radius: 24)
    }

    // MARK: - نافذة كم نضيف؟
    private var addMoneyModal: some View {
        ZStack {
            Color(red: 40/255, green: 24/255, blue: 62/255)
                .opacity(0.45)
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation(.spring(duration: 0.25)) {
                        viewModel.showAddMoneyModal = false
                    }
                }

            VStack(spacing: 28) {
                ZStack {
                    Text("كم نضيف؟")
                        .font(.system(size: 32, weight: .medium))
                        .foregroundStyle(Color(red: 34/255, green: 26/255, blue: 44/255))

                    HStack {
                        Spacer()
                        Button {
                            withAnimation(.spring(duration: 0.25)) {
                                viewModel.showAddMoneyModal = false
                            }
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(Color(red: 74/255, green: 46/255, blue: 111/255))
                                .frame(width: 44, height: 44)
                                .background(Color(red: 243/255, green: 239/255, blue: 248/255), in: Circle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                Text("تقدر تضيف لحد \(viewModel.toArabicDigits(viewModel.remainingToAdd)) ريال")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(Color(red: 74/255, green: 46/255, blue: 111/255))
                    .padding(.top, -16)
                HStack(spacing: 18) {
                    ForEach(MoneyDenomination.allCases) { denom in
                        let allowed = viewModel.canAdd(denom)
                       
                       
                        Button {
                            withAnimation(.spring(duration: 0.25)) {
                                viewModel.addMoney(denom)
                            }
                        } label: {
                            VStack(spacing: 18) {
                                Image(denom.imageName)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(height: 112)

                                Text(denom.title)
                                    .font(.system(size: 24, weight: .medium))
                                    .foregroundStyle(Color(red: 34/255, green: 26/255, blue: 44/255))
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 24)
                            .frame(maxWidth: .infinity)
                            .frame(minHeight: 230)
                            .background {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 24)
                                        .fill(Color(red: 196/255, green: 179/255, blue: 222/255))
                                        .offset(y: 5)
                                    RoundedRectangle(cornerRadius: 24)
                                        .fill(Color(red: 243/255, green: 239/255, blue: 248/255))
                                }
                            }
                        }
                        .buttonStyle(.plain)
                        .opacity(allowed ? 1 : 0.35)
                        .disabled(!allowed)
                    }
                }
            }
            .padding(32)
            .frame(maxWidth: 740)
            .background {
                ZStack {
                    RoundedRectangle(cornerRadius: 34)
                        .fill(Color(red: 196/255, green: 179/255, blue: 222/255))
                        .offset(y: 6)
                    RoundedRectangle(cornerRadius: 34)
                        .fill(.white)
                }
            }
            .padding(.horizontal, 36)
        }
    }

    // MARK: - زر التالي
        private var nextButton: some View {
            Button {
                // ربط الانتقال للشاشة التالية لاحقاً
                viewModel.priceText = ""
                viewModel.navigationPath.append(.priceEntry)
               
            } label: {
                HStack(spacing: 12) {
                    Text("التالي")
                        .font(.system(size: 26, weight: .medium))
                    Image(systemName: "chevron.left")
                        .font(.system(size: 20, weight: .semibold))
                        .environment(\.layoutDirection, .leftToRight)
                        .toolbar(.hidden, for: .navigationBar)
                }
                .foregroundStyle(Color(red: 61/255, green: 41/255, blue: 89/255))
                .frame(minWidth: 220, maxWidth: 260)
                .frame(height: 74)
                .background {
                    ZStack {
                        RoundedRectangle(cornerRadius: 22)
                            .fill(Color(red: 196/255, green: 179/255, blue: 222/255))
                            .offset(y: 5)
                        RoundedRectangle(cornerRadius: 22)
                            .fill(.white)
                    }
                }
            }
            .buttonStyle(.plain)
            .helpHint(helpPresses, isTarget: !(viewModel.isEmpty && viewModel.childCanAdd), radius: 22)
        }
    private var guideAvatar: some View { LuluFace() }
}

#Preview("أفقي", traits: .landscapeLeft) {
    MyWallet(viewModel: WalletViewModel())
}

#Preview("عمودي", traits: .portrait) {
    MyWallet(viewModel: WalletViewModel())
}

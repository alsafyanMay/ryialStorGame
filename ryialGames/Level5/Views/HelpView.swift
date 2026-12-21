import SwiftUI

/// زر المساعدة: لولو تشرح المستوى بحركة بسيطة، الشيبس والمويه يدخلون الكيس.
struct HelpView: View {
    let onClose: () -> Void

    @State private var isPlaying = false
    @State private var progress: CGFloat = 0
    @State private var itemsInBag = false
    @State private var run = 0

    var body: some View {
        ZStack {
            Image("l5_help_background").resizable().place(0, 0, 1180, 820)
            RaisedCard(radius: 28).place(150, 118, 880, 506)
            scene
                .frame(width: 856, height: 482)
                .clipShape(RoundedRectangle(cornerRadius: 18))
                .place(162, 130, 856, 482)
            NextButtonPlain(title: "يلا نجرب", action: onClose).place(606, 704, 380, 80)
            Button { play() } label: {
                ZStack {
                    RoundedRectangle(cornerRadius: 24).fill(L5.deep)
                    RoundedRectangle(cornerRadius: 24).line(L5.wallLine, 4).padding(2)
                    HStack(spacing: 14) {
                        L5Text("نشوف مرة ثانية", 26, color: .white)
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
            }
            .buttonStyle(PressStyle())
            .place(194, 704, 380, 80)
            .accessibilityLabel("نشوف مرة ثانية")
        }
        .task(id: run) { await animate() }
    }

    private func play() { run += 1 }

    private func animate() async {
        guard run > 0 else { return }
        withAnimation(nil) {
            isPlaying = true
            progress = 0
            itemsInBag = false
        }
        try? await Task.sleep(nanoseconds: 100_000_000)
        guard !Task.isCancelled else { return }
        withAnimation(.linear(duration: 5)) { progress = 1 }
        try? await Task.sleep(nanoseconds: 1_800_000_000)
        guard !Task.isCancelled else { return }
        withAnimation(.easeInOut(duration: 1.4)) { itemsInBag = true }
    }

    /// الإحداثيات من أعلى يسار الفيديو.
    private var scene: some View {
        ZStack {
            Rectangle().fill(L5.wallLine).place(0, 0, 856, 482)
            Rectangle().fill(L5.mid).place(0, 360, 856, 122)
            if isPlaying {
                L5Image("girl_pointing").place(6, 122, 368, 359)
            } else {
                L5Image("girl").place(40, 58, 166, 410)
            }
            BagHandle().line(L5.deep, 8).place(468, 160, 64, 51)
            L5Image("lays_mango")
                .scaleEffect(itemsInBag ? 0.6 : 1)
                .place(itemsInBag ? 442 : 682, itemsInBag ? 190 : 162, 117, 170)
            L5Image("nova_water")
                .scaleEffect(itemsInBag ? 0.6 : 1)
                .place(itemsInBag ? 495 : 602, itemsInBag ? 190 : 162, 53, 170)
            BagFront().scaleEffect(0.7778).place(410, 194, 180, 148)
            if isPlaying {
                Capsule().fill(Color.white).place(443, 358, 338, 56)
                L5Text(BasketTexts.help, 26).place(443, 358, 338, 56)
            } else {
                Button { play() } label: {
                    ZStack {
                        Circle().fill(Color.white)
                        Circle().fill(L5.deep).padding(6)
                        PolyLine.triangle.fill(Color.white).frame(width: 44, height: 52).offset(x: 5)
                    }
                }
                .buttonStyle(PressStyle())
                .place(500, 140, 144, 144)
                .accessibilityLabel("شغّل المثال")
            }
            ZStack(alignment: .trailing) {
                Capsule().fill(Color.white)
                Capsule().fill(L5.gold).frame(width: 24 + 756 * progress)
            }
            .place(38, 439, 780, 12)
        }
    }
}

/// زر أبيض فيه علامة تشغيل.
struct NextButtonPlain: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                RaisedCard(radius: 26, shadow: L5.light, depth: 7)
                HStack(spacing: 18) {
                    L5Text(title, 28, color: L5.deep)
                    PolyLine.triangle.line(L5.deep, 3.5).frame(width: 13, height: 16)
                }
            }
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(title)
    }
}

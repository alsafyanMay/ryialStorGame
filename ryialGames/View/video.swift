import SwiftUI
import AVKit

struct video: View {
    @State private var viewModel = ViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 20) {
            HStack {
                VStack(alignment: .leading) {
                    Text("كيف أشتري من البقالة؟")
                        .font(.largeTitle.bold())
                        .foregroundStyle(Color("TextColor"))
                    Text("شاهد الفيديو ثم قلّد الخطوات")
                        .font(.title3)
                        .foregroundStyle(Color("FocusColor"))
                }

                Spacer()

                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.title)
                        .foregroundStyle(Color("TextColor"))
                        .padding(20)
                        .background(Color("LightLilacColor"))
                        .clipShape(Circle())
                }
            }
            VideoPlayer(player: viewModel.player)
                .cornerRadius(30)

            HStack {
                ForEach(0..<viewModel.titles.count, id: \.self) { i in
                    Button {
                        viewModel.goToStep(i)
                    } label: {
                        VStack {
                            Text(viewModel.numbers[i])
                            Text(viewModel.titles[i])
                        }
                        .font(.title3.bold())
                        .frame(maxWidth: .infinity)
                        .padding()
                        .foregroundStyle(viewModel.currentStep == i ? Color.white : Color("FocusColor"))
                        .background(viewModel.currentStep == i ? Color("ButtonColor") : Color("LightLilacColor"))
                        .cornerRadius(24)
                    }
                }
            }
            Button {
                viewModel.replay()
            } label: {
                Label("أعد الفيديو", systemImage: "arrow.counterclockwise")
                    .font(.title2.bold())
                    .foregroundStyle(Color("TextColor"))
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color("LightLilacColor"))
                    .clipShape(Capsule())
            }

            
        }
        .padding(30)
        .background(Color("CardColor"))
        .environment(\.layoutDirection, .rightToLeft)
        .onDisappear { viewModel.player.pause() }
    }

}

#Preview {
    video()
}

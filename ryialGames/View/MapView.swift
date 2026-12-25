import SwiftUI
import SwiftData

struct MapView: View {

    @State private var viewModel = ViewModel()
    @Query(sort: \Level.order) private var levels: [Level]
    @Environment(\.modelContext) private var context


    var body: some View {
        levelButtons
        .ignoresSafeArea()
        .background {
            Image(.bank)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
        }
        .overlay(alignment: .bottom) {
            missionCard
        }
        .overlay(alignment: .top) {
            topBar
        }.fullScreenCover(isPresented: $viewModel.showSettings, onDismiss: { viewModel = ViewModel() }) {
            ParentSettingsView()
        }
    }

    private var levelButtons: some View {
        GeometryReader { screen in
            ForEach(Array(levels.prefix(5).enumerated()), id: \.element.id) { index, level in
                let state = viewModel.state(of: index + 1)
                let isDone: Bool = state == .done
                let isCurrent: Bool = state == .current
                let x: CGFloat = screen.size.width * viewModel.spots[index].x
                let y: CGFloat = screen.size.height * viewModel.spots[index].y
                let iconColor: Color = isDone ? Color.greenText : Color.button
                let fillColor: Color = isDone ? Color("GreenColor").mix(with: .white, by: 0.85) : isCurrent ? Color.card : Color.lightLilac
                let ringColor: Color = isDone ? Color("GreenColor") : isCurrent ? Color.gold : Color.lilac
                let badgeIcon: String = isDone ? "checkmark" : "lock"
                let badgeFill: Color = isDone ? Color.greenText : Color.white
                let badgeColor: Color = isDone ? Color.white : Color.button

                Button {
                    viewModel.select(index + 1)
                } label: {
                    Image(systemName: viewModel.icons[index])
                        .font(.system(size: 44))
                        .foregroundStyle(iconColor)
                        .frame(width: 112, height: 112)
                        .background(fillColor, in: Circle())
                        .overlay(Circle().stroke(ringColor, lineWidth: 10))
                        .compositingGroup()
                        .shadow(color: .black.opacity(0.25), radius: 0, y: 6)
                        .overlay(alignment: .topTrailing) {
                            if !isCurrent {
                                Image(systemName: badgeIcon)
                                    .font(.system(size: 22, weight: .bold))
                                    .foregroundStyle(badgeColor)
                                    .frame(width: 44, height: 44)
                                    .background(badgeFill, in: Circle())
                                    .overlay(Circle().stroke(Color.button, lineWidth: 3))
                            }
                        }
                }
                .allowsHitTesting(state != .locked)
                .overlay(alignment: .bottom) {
                    Text(level.title)
                        .font(.title2)
                        .foregroundStyle(.white)
                        .fixedSize()
                        .offset(y: 45)
                }
                .position(x: x, y: y)
            }
        }
    }

    @ViewBuilder
    private var missionCard: some View {
        if levels.count >= viewModel.selectedOrder {
            HStack(spacing: 20) {
                Button {
                    viewModel.complete(viewModel.selectedOrder)
                } label: {
                    HStack(spacing: 16) {
                        Text("يلا نبدأ")
                        Image(systemName: "play.fill")
                    }
                    .font(.title.bold())
                    .foregroundStyle(.white)
                    .frame(width: 240, height: 84)
                    .background(.button, in: RoundedRectangle(cornerRadius: 20))
                }

                Spacer()

                VStack(alignment: .trailing) {
                    Text("مهمتك الآن")
                        .font(.title3)
                        .foregroundStyle(.gray)
                    Text(viewModel.shortTitle(levels[viewModel.selectedOrder - 1].title))
                        .font(.title.bold())
                        .foregroundStyle(Color.text)
                }

                Image(viewModel.images[viewModel.selectedOrder - 1])
                    .resizable()
                    .scaledToFit()
                    .frame(width: 140, height: 80)
            }
            .padding(.horizontal, 20)
            .frame(width: 700, height: 124)
            .background {
                RoundedRectangle(cornerRadius: 32)
                    .fill(Color.card)
                    .shadow(color: Color.lilac, radius: 0, y: 6)
            }
            .padding(.bottom)
            .environment(\.layoutDirection, .leftToRight)
        }
    }

    private var topBar: some View {
        HStack(spacing: 18) {
            Button {
                viewModel.showSettings = true
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .frame(width: 72, height: 72)
                    .background(.white, in: Capsule())
            }

            Button {
            } label: {
                Image(systemName: "speaker.wave.2")
                    .frame(width: 72, height: 72)
                    .background(.white, in: Capsule())
            }

            HStack(spacing: 16) {
                Text(viewModel.starsText)
                        .onAppear { viewModel.loadStars(context: context) }
                Image(systemName: "star.fill")
                    .foregroundStyle(.gold)
            }
            .frame(width: 160, height: 72)
            .background(.white, in: Capsule())

            Spacer()

            Button {
            } label: {
                HStack(spacing: 18) {
                    Text("محفظتي")
                    Image(systemName: "wallet.pass")
                }
                .frame(width: 255, height: 72)
                .background(.white, in: Capsule())
            }

            Image(.logo)
                .resizable()
                .frame(width: 72, height: 72)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .font(.system(size: 30))
        .foregroundStyle(.button)
        .padding(.horizontal, 32)
        .padding(.top)
        .environment(\.layoutDirection, .leftToRight)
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

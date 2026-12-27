import SwiftUI
import Playgrounds

struct ContentView: View {
    @State private var walletViewModel = WalletViewModel()
    var body: some View {
        NavigationStack(path: $walletViewModel.navigationPath) {
            MyWallet(viewModel: walletViewModel)
                .navigationDestination(for: WalletStep.self) { step in
                    switch step {
                    case .wallet:
                        MyWallet(viewModel: walletViewModel)
                    case .priceEntry, .result:
                        PriceEntryView(viewModel: walletViewModel)
                    }
                }
        }
        .environment(\.layoutDirection, .rightToLeft)
           
    }
}

#Preview {
    ContentView()
}

#Playground {
    _ = 1 + 2
}

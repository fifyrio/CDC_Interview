import SwiftUI
import RxSwift

struct CryptoListView: View {
    @StateObject private var viewModel = ListViewModel()

    var body: some View {
        NavigationView {
            VStack {
                TextField("Search for a token", text: $viewModel.searchText)
                    .padding(8)
                List(viewModel.displayItems, id: \.id) { priceItem in
                    ItemView(priceItem: priceItem)
                }
            }
            .task {
                await viewModel.fetchItems()
            }
        }
    }
}

struct ItemView: View {
    private let formatter = CryptoFormatter.shared
    let priceItem: any PriceItemViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(priceItem.name)
                .font(.headline)
            Text(formattedPrice)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }

    private var formattedPrice: String {
        let usdFormatted = formatter.format(value: priceItem.usdPrice, decimalPlaces: 2)

        if let eur = priceItem.eurPrice {
            let eurFormatted = formatter.format(value: eur, decimalPlaces: 2)
            return "USD: \(usdFormatted) EUR: \(eurFormatted)"
        }

        return "Price: \(usdFormatted)"
    }
}

@MainActor
class ListViewModel: ObservableObject {
    @Published var searchText: String = ""
    @Published var displayItems: [any PriceItemViewModel] = []

    private let disposeBag = DisposeBag()
    private let dependency: Dependency = .shared
    private let usdUseCase: USDPriceUseCase
    private let allPriceUseCase: AllPriceUseCase
    private let featureFlagProvider: FeatureFlagProvider

    init(
        usdUseCase: USDPriceUseCase? = nil,
        allPriceUseCase: AllPriceUseCase? = nil,
        featureFlagProvider: FeatureFlagProvider? = nil
    ) {
        self.usdUseCase = usdUseCase ?? dependency.resolve(USDPriceUseCase.self) ?? .shared
        self.allPriceUseCase = allPriceUseCase ?? dependency.resolve(AllPriceUseCase.self) ?? .shared
        self.featureFlagProvider = featureFlagProvider ?? dependency.resolve(FeatureFlagProvider.self)!

        setupFeatureFlagObserver()
    }

    private func setupFeatureFlagObserver() {
        featureFlagProvider.observeFlagValue(falg: .supportEUR)
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] _ in
                Task {
                    await self?.fetchItems()
                }
            })
            .disposed(by: disposeBag)
    }

    func fetchItems() async {
        let isEURSupported = featureFlagProvider.getValue(falg: .supportEUR)

        if isEURSupported {
            let items = try? await allPriceUseCase.fetchItemsAsync()
            displayItems = items ?? []
        } else {
            let items = try? await usdUseCase.fetchItemsAsync()
            displayItems = items ?? []
        }
    }
}

#Preview {
    CryptoListView()
}

import SwiftUI
import Combine


// MARK: - List View

struct CryptoListView: View {
    @StateObject private var viewModel: ListViewModel
    @StateObject private var router: CryptoRouter

    init(viewModel: ListViewModel? = nil, router: CryptoRouter? = nil) {
        let dependency = Dependency.shared
        _viewModel = StateObject(wrappedValue: viewModel ?? ListViewModel())
        _router = StateObject(wrappedValue: router ?? dependency.resolve(CryptoRouter.self) ?? CryptoRouter())
    }

    var body: some View {
        NavigationStack(path: $router.path) {
            VStack {
                TextField("Search for a token", text: $viewModel.searchText)
                    .padding(8)
                List(viewModel.displayItems, id: \.id) { priceItem in
                    Button {
                        viewModel.didSelectItem(priceItem)
                    } label: {
                        ItemView(priceItem: priceItem)
                    }
                    .buttonStyle(.plain)
                }
            }
            .navigationDestination(for: CryptoRoute.self) { route in
                router.destination(for: route)
            }
            .task {
                await viewModel.fetchItems()
            }
        }
        .environmentObject(router)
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

    private var allItems: [any PriceItemViewModel] = []
    private var cancellables = Set<AnyCancellable>()
    private let dependency: Dependency = .shared
    private let usdUseCase: USDPriceUseCase
    private let allPriceUseCase: AllPriceUseCase
    private let featureFlagProvider: FeatureFlagProvider
    private let router: CryptoRouter

    init(
        usdUseCase: USDPriceUseCase? = nil,
        allPriceUseCase: AllPriceUseCase? = nil,
        featureFlagProvider: FeatureFlagProvider? = nil,
        router: CryptoRouter? = nil
    ) {
        self.usdUseCase = usdUseCase ?? dependency.resolve(USDPriceUseCase.self) ?? .shared
        self.allPriceUseCase = allPriceUseCase ?? dependency.resolve(AllPriceUseCase.self) ?? .shared
        self.featureFlagProvider = featureFlagProvider ?? dependency.resolve(FeatureFlagProvider.self)!
        self.router = router ?? dependency.resolve(CryptoRouter.self) ?? CryptoRouter()

        setupFeatureFlagObserver()
        setupSearchObserver()
    }

    private func setupFeatureFlagObserver() {
        featureFlagProvider.publisher(for: .supportEUR)
            .sink { [weak self] _ in
                Task { @MainActor in
                    await self?.fetchItems()
                }
            }
            .store(in: &cancellables)
    }

    private func setupSearchObserver() {
        $searchText
            .debounce(for: .milliseconds(300), scheduler: DispatchQueue.main)
            .sink { [weak self] query in
                self?.filterItems(with: query)
            }
            .store(in: &cancellables)
    }

    func fetchItems() async {
        let isEURSupported = featureFlagProvider.getValue(flag: .supportEUR)

        if isEURSupported {
            let items = try? await allPriceUseCase.fetchItems()
            allItems = items ?? []
        } else {
            let items = try? await usdUseCase.fetchItems()
            allItems = items ?? []
        }

        filterItems(with: searchText)
    }

    private func filterItems(with query: String) {
        guard !query.isEmpty else {
            displayItems = allItems
            return
        }

        displayItems = allItems.filter { item in
            item.name.localizedCaseInsensitiveContains(query)
        }
    }

    func didSelectItem(_ item: any PriceItemViewModel) {
        let detailViewModel = createDetailViewModel(for: item)
        router.navigate(to: .detail(detailViewModel))
    }

    private func createDetailViewModel(for item: any PriceItemViewModel) -> CryptoDetailViewModel {
        let supportEUR = featureFlagProvider.getValue(flag: .supportEUR)
        return CryptoDetailViewModel(from: item, supportEUR: supportEUR)
    }
}

#Preview {
    CryptoListView()
}

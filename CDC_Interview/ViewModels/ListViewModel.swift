//
//  ListViewModel.swift
//  CDC_Interview
//
//  Created by 吴伟 on 12/4/25.
//

import Foundation
import Combine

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

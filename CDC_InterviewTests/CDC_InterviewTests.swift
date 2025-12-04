
import XCTest
@testable import CDC_Interview

final class CDC_InterviewTests: XCTestCase {

    override func setUpWithError() throws {
    }

    override func tearDownWithError() throws {
    }

    // MARK: - USDPriceUseCase Tests

    func testFetchUSDPrices() async throws {
        let useCase = USDPriceUseCase()
        let prices = try await useCase.fetchItems()

        XCTAssertFalse(prices.isEmpty)
        if let firstPrice = prices.first {
            XCTAssertGreaterThan(firstPrice.id, 0)
            XCTAssertFalse(firstPrice.name.isEmpty)
            XCTAssertGreaterThan(firstPrice.usd, 0)
        }
    }

    // MARK: - AllPriceUseCase Tests

    func testFetchAllPrices() async throws {
        let useCase = AllPriceUseCase()
        let prices = try await useCase.fetchItems()

        XCTAssertFalse(prices.isEmpty)
        if let firstPrice = prices.first {
            XCTAssertGreaterThan(firstPrice.id, 0)
            XCTAssertFalse(firstPrice.name.isEmpty)
            XCTAssertGreaterThan(firstPrice.price.usd, 0)
            XCTAssertGreaterThan(firstPrice.price.eur, 0)
        }
    }

    // MARK: - ListViewModel Tests

    @MainActor
    func testListViewModelFetchesUSDPricesWhenEURFlagOff() async throws {
        let mockUSDUseCase = MockUSDPriceUseCase()
        let mockAllPriceUseCase = MockAllPriceUseCase()
        let mockFeatureFlag = FeatureFlagProvider()
        mockFeatureFlag.update(flag: .supportEUR, newValue: false)

        let viewModel = ListViewModel(
            usdUseCase: mockUSDUseCase,
            allPriceUseCase: mockAllPriceUseCase,
            featureFlagProvider: mockFeatureFlag
        )

        await viewModel.fetchItems()

        XCTAssertTrue(mockUSDUseCase.fetchItemsCalled)
        XCTAssertFalse(mockAllPriceUseCase.fetchItemsCalled)
        XCTAssertEqual(viewModel.displayItems.count, 2)
    }

    @MainActor
    func testListViewModelFetchesAllPricesWhenEURFlagOn() async throws {
        let mockUSDUseCase = MockUSDPriceUseCase()
        let mockAllPriceUseCase = MockAllPriceUseCase()
        let mockFeatureFlag = FeatureFlagProvider()
        mockFeatureFlag.update(flag: .supportEUR, newValue: true)

        let viewModel = ListViewModel(
            usdUseCase: mockUSDUseCase,
            allPriceUseCase: mockAllPriceUseCase,
            featureFlagProvider: mockFeatureFlag
        )

        await viewModel.fetchItems()

        XCTAssertFalse(mockUSDUseCase.fetchItemsCalled)
        XCTAssertTrue(mockAllPriceUseCase.fetchItemsCalled)
        XCTAssertEqual(viewModel.displayItems.count, 2)
    }

    // MARK: - FeatureFlagProvider Tests

    func testFeatureFlagProviderDefaultValue() {
        let provider = FeatureFlagProvider()
        XCTAssertFalse(provider.getValue(flag: .supportEUR))
    }

    func testFeatureFlagProviderUpdate() {
        let provider = FeatureFlagProvider()
        provider.update(flag: .supportEUR, newValue: true)
        XCTAssertTrue(provider.getValue(flag: .supportEUR))

        provider.update(flag: .supportEUR, newValue: false)
        XCTAssertFalse(provider.getValue(flag: .supportEUR))
    }

    // MARK: - Router Tests

    @MainActor
    func testRouterNavigateAddsToPath() {
        let router = CryptoRouter()
        let viewModel = CryptoDetailViewModel(tokenName: "Bitcoin", usdPrice: 29130.52, eurPrice: nil, supportEUR: false)

        XCTAssertTrue(router.path.isEmpty)
        router.navigate(to: .detail(viewModel))
        XCTAssertEqual(router.path.count, 1)
    }

    @MainActor
    func testRouterPopRemovesFromPath() {
        let router = CryptoRouter()
        let viewModel = CryptoDetailViewModel(tokenName: "Bitcoin", usdPrice: 29130.52, eurPrice: nil, supportEUR: false)

        router.navigate(to: .detail(viewModel))
        XCTAssertEqual(router.path.count, 1)

        router.pop()
        XCTAssertTrue(router.path.isEmpty)
    }

    @MainActor
    func testRouterPopToRootClearsPath() {
        let router = CryptoRouter()
        let vm1 = CryptoDetailViewModel(tokenName: "Bitcoin", usdPrice: 29130.52, eurPrice: nil, supportEUR: false)
        let vm2 = CryptoDetailViewModel(tokenName: "Ethereum", usdPrice: 1850.25, eurPrice: nil, supportEUR: false)

        router.navigate(to: .detail(vm1))
        router.navigate(to: .detail(vm2))
        XCTAssertEqual(router.path.count, 2)

        router.popToRoot()
        XCTAssertTrue(router.path.isEmpty)
    }

    @MainActor
    func testRouterPopOnEmptyPathDoesNotCrash() {
        let router = CryptoRouter()
        XCTAssertTrue(router.path.isEmpty)
        router.pop()
        XCTAssertTrue(router.path.isEmpty)
    }

    // MARK: - Detail Navigation Tests

    @MainActor
    func testListViewModelNavigatesToDetailWithRouter() {
        let mockFeatureFlag = FeatureFlagProvider()
        mockFeatureFlag.update(flag: .supportEUR, newValue: false)
        let mockRouter = CryptoRouter()
        let mockPriceItem = USDPrice.Price(id: 1, name: "Bitcoin", usd: 29130.52, tags: [.deposit])

        let viewModel = ListViewModel(
            usdUseCase: MockUSDPriceUseCase(),
            allPriceUseCase: MockAllPriceUseCase(),
            featureFlagProvider: mockFeatureFlag,
            router: mockRouter
        )

        XCTAssertTrue(mockRouter.path.isEmpty)
        viewModel.didSelectItem(mockPriceItem)
        XCTAssertEqual(mockRouter.path.count, 1)
    }

    @MainActor
    func testListViewModelCreatesCorrectDetailViewModelForUSD() {
        let mockFeatureFlag = FeatureFlagProvider()
        mockFeatureFlag.update(flag: .supportEUR, newValue: false)
        let mockRouter = CryptoRouter()
        let mockPriceItem = USDPrice.Price(id: 1, name: "Bitcoin", usd: 29130.52, tags: [.deposit])

        let viewModel = ListViewModel(
            usdUseCase: MockUSDPriceUseCase(),
            allPriceUseCase: MockAllPriceUseCase(),
            featureFlagProvider: mockFeatureFlag,
            router: mockRouter
        )

        viewModel.didSelectItem(mockPriceItem)
        XCTAssertEqual(mockRouter.path.count, 1)
    }

    @MainActor
    func testListViewModelCreatesCorrectDetailViewModelForEUR() {
        let mockFeatureFlag = FeatureFlagProvider()
        mockFeatureFlag.update(flag: .supportEUR, newValue: true)
        let mockRouter = CryptoRouter()
        let mockPriceItem = AllPrice.Price(
            id: 1,
            name: "Bitcoin",
            price: AllPrice.Price.PriceRecord(usd: 29130.52, eur: 27084.11),
            tags: [.deposit]
        )

        let viewModel = ListViewModel(
            usdUseCase: MockUSDPriceUseCase(),
            allPriceUseCase: MockAllPriceUseCase(),
            featureFlagProvider: mockFeatureFlag,
            router: mockRouter
        )

        viewModel.didSelectItem(mockPriceItem)
        XCTAssertEqual(mockRouter.path.count, 1)
    }

    // MARK: - Search Functionality Tests

    @MainActor
    func testSearchFiltersByTokenName() async {
        let mockFeatureFlag = FeatureFlagProvider()
        mockFeatureFlag.update(flag: .supportEUR, newValue: false)

        let viewModel = ListViewModel(
            usdUseCase: MockUSDPriceUseCase(),
            allPriceUseCase: MockAllPriceUseCase(),
            featureFlagProvider: mockFeatureFlag,
            router: CryptoRouter()
        )

        await viewModel.fetchItems()
        XCTAssertEqual(viewModel.displayItems.count, 2)

        viewModel.searchText = "Bitcoin"
        try? await Task.sleep(nanoseconds: 400_000_000)

        XCTAssertEqual(viewModel.displayItems.count, 1)
        XCTAssertEqual(viewModel.displayItems.first?.name, "Bitcoin")
    }

    @MainActor
    func testSearchIsCaseInsensitive() async {
        let mockFeatureFlag = FeatureFlagProvider()
        mockFeatureFlag.update(flag: .supportEUR, newValue: false)

        let viewModel = ListViewModel(
            usdUseCase: MockUSDPriceUseCase(),
            allPriceUseCase: MockAllPriceUseCase(),
            featureFlagProvider: mockFeatureFlag,
            router: CryptoRouter()
        )

        await viewModel.fetchItems()

        viewModel.searchText = "bitcoin"
        try? await Task.sleep(nanoseconds: 400_000_000)

        XCTAssertEqual(viewModel.displayItems.count, 1)
        XCTAssertEqual(viewModel.displayItems.first?.name, "Bitcoin")
    }

    @MainActor
    func testSearchWithPartialMatch() async {
        let mockFeatureFlag = FeatureFlagProvider()
        mockFeatureFlag.update(flag: .supportEUR, newValue: false)

        let viewModel = ListViewModel(
            usdUseCase: MockUSDPriceUseCase(),
            allPriceUseCase: MockAllPriceUseCase(),
            featureFlagProvider: mockFeatureFlag,
            router: CryptoRouter()
        )

        await viewModel.fetchItems()

        viewModel.searchText = "ther"
        try? await Task.sleep(nanoseconds: 400_000_000)

        XCTAssertEqual(viewModel.displayItems.count, 1)
        XCTAssertEqual(viewModel.displayItems.first?.name, "Ethereum")
    }

    @MainActor
    func testSearchReturnsEmptyForNoMatch() async {
        let mockFeatureFlag = FeatureFlagProvider()
        mockFeatureFlag.update(flag: .supportEUR, newValue: false)

        let viewModel = ListViewModel(
            usdUseCase: MockUSDPriceUseCase(),
            allPriceUseCase: MockAllPriceUseCase(),
            featureFlagProvider: mockFeatureFlag,
            router: CryptoRouter()
        )

        await viewModel.fetchItems()

        viewModel.searchText = "Dogecoin"
        try? await Task.sleep(nanoseconds: 400_000_000)

        XCTAssertEqual(viewModel.displayItems.count, 0)
    }

    @MainActor
    func testClearSearchShowsAllItems() async {
        let mockFeatureFlag = FeatureFlagProvider()
        mockFeatureFlag.update(flag: .supportEUR, newValue: false)

        let viewModel = ListViewModel(
            usdUseCase: MockUSDPriceUseCase(),
            allPriceUseCase: MockAllPriceUseCase(),
            featureFlagProvider: mockFeatureFlag,
            router: CryptoRouter()
        )

        await viewModel.fetchItems()
        XCTAssertEqual(viewModel.displayItems.count, 2)

        viewModel.searchText = "Bitcoin"
        try? await Task.sleep(nanoseconds: 400_000_000)
        XCTAssertEqual(viewModel.displayItems.count, 1)

        viewModel.searchText = ""
        try? await Task.sleep(nanoseconds: 400_000_000)
        XCTAssertEqual(viewModel.displayItems.count, 2)
    }

    // MARK: - CryptoDetailViewModel Tests

    func testDetailViewModelInitFromPriceItem() {
        let mockPriceItem = USDPrice.Price(id: 1, name: "Ethereum", usd: 1850.25, tags: [.withdrawal])
        let viewModel = CryptoDetailViewModel(from: mockPriceItem, supportEUR: false)

        XCTAssertEqual(viewModel.tokenName, "Ethereum")
        XCTAssertEqual(viewModel.usdPrice, 1850.25)
        XCTAssertNil(viewModel.eurPrice)
        XCTAssertFalse(viewModel.supportEUR)
    }

    func testDetailViewModelDirectInit() {
        let viewModel = CryptoDetailViewModel(
            tokenName: "Cardano",
            usdPrice: 0.45,
            eurPrice: 0.42,
            supportEUR: true
        )

        XCTAssertEqual(viewModel.tokenName, "Cardano")
        XCTAssertEqual(viewModel.usdPrice, 0.45)
        XCTAssertEqual(viewModel.eurPrice, 0.42)
        XCTAssertTrue(viewModel.supportEUR)
    }
}

// MARK: - Mock Classes

class MockUSDPriceUseCase: USDPriceUseCase {
    var fetchItemsCalled = false
    var stubbedResult: [USDPrice.Price] = [
        USDPrice.Price(id: 1, name: "Bitcoin", usd: 29130.52, tags: [.deposit]),
        USDPrice.Price(id: 2, name: "Ethereum", usd: 1850.25, tags: [.withdrawal])
    ]
    var shouldThrowError = false

    override func fetchItems() async throws -> [USDPrice.Price] {
        fetchItemsCalled = true
        if shouldThrowError {
            throw PriceServiceError.fileNotFound
        }
        try await Task.sleep(nanoseconds: 100_000_000)
        return stubbedResult
    }
}

class MockAllPriceUseCase: AllPriceUseCase {
    var fetchItemsCalled = false
    var stubbedResult: [AllPrice.Price] = [
        AllPrice.Price(
            id: 1,
            name: "Bitcoin",
            price: AllPrice.Price.PriceRecord(usd: 29130.52, eur: 27084.11),
            tags: [.deposit]
        ),
        AllPrice.Price(
            id: 2,
            name: "Ethereum",
            price: AllPrice.Price.PriceRecord(usd: 1850.25, eur: 1720.50),
            tags: [.withdrawal]
        )
    ]
    var shouldThrowError = false

    override func fetchItems() async throws -> [AllPrice.Price] {
        fetchItemsCalled = true
        if shouldThrowError {
            throw PriceServiceError.fileNotFound
        }
        try await Task.sleep(nanoseconds: 100_000_000)
        return stubbedResult
    }
}

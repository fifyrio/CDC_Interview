
import XCTest
@testable import CDC_Interview

final class CDC_InterviewTests: XCTestCase {

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }

    // MARK: - USDPriceUseCase Tests

    func testFetchUSDPrices() async throws {
        let useCase = USDPriceUseCase()
        let prices = try await useCase.fetchItems()

        XCTAssertFalse(prices.isEmpty, "USD prices should not be empty")

        // Verify the structure of returned data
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

        XCTAssertFalse(prices.isEmpty, "All prices should not be empty")

        // Verify the structure of returned data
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

        // Simulate API delay
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds for tests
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

        // Simulate API delay
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds for tests
        return stubbedResult
    }
}

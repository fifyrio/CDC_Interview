import Foundation

enum Tag: String, Decodable {
    case deposit = "deposit"
    case withdrawal = "withdrawal"
}

// MARK: - Protocol to unify USD-only and multi-currency price displays
protocol PriceItemViewModel: Identifiable {
    var id: Int { get }
    var name: String { get }
    var usdPrice: Decimal { get }
    var eurPrice: Decimal? { get }
    var tags: [Tag] { get }
}

// MARK: - v1 API: USD only
struct USDPrice: Decodable {
    struct Price: Decodable, Identifiable {
        let id: Int
        let name: String
        let usd: Decimal
        let tags: [Tag]
    }

    let data: [Price]
}

extension USDPrice.Price: PriceItemViewModel {
    var usdPrice: Decimal { usd }
    var eurPrice: Decimal? { nil }
}

// MARK: - v2 API: Multi-currency
struct AllPrice: Decodable {
    struct Price: Decodable, Identifiable {
        struct PriceRecord: Decodable {
            let usd: Decimal
            let eur: Decimal
        }

        let id: Int
        let name: String
        let price: PriceRecord
        let tags: [Tag]
    }

    let data: [Price]
}

extension AllPrice.Price: PriceItemViewModel {
    var usdPrice: Decimal { price.usd }
    var eurPrice: Decimal? { price.eur }
}

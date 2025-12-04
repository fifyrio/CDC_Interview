
import Foundation

enum PriceServiceError: Error {
    case fileNotFound
    case decodingFailed(Error)
}

class USDPriceUseCase {
    static var shared: USDPriceUseCase = .init()
    
    func fetchItems() async throws -> [USDPrice.Price] {
        // Simulate API response
        try await Task.sleep(nanoseconds: 2_000_000_000)

        guard let path = Bundle.main.path(forResource: "usdPrices", ofType: "json"),
              let data = try? Data(contentsOf: URL(fileURLWithPath: path)) else {
            throw PriceServiceError.fileNotFound
        }

        do {
            let response = try JSONDecoder().decode(USDPrice.self, from: data)
            return response.data
        } catch {
            throw PriceServiceError.decodingFailed(error)
        }
    }
}

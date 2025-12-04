
import Foundation

class AllPriceUseCase {
    static var shared: AllPriceUseCase = .init()

    /// v2 API simulation
    func fetchItems() async throws -> [AllPrice.Price] {        
        try await Task.sleep(nanoseconds: 2_000_000_000)

        guard let path = Bundle.main.path(forResource: "allPrices", ofType: "json"),
              let data = try? Data(contentsOf: URL(fileURLWithPath: path)) else {
            throw PriceServiceError.fileNotFound
        }

        do {
            let response = try JSONDecoder().decode(AllPrice.self, from: data)
            return response.data
        } catch {
            throw PriceServiceError.decodingFailed(error)
        }
    }
}


import Foundation
import Combine

enum FeatureFlagType {
    case supportEUR
}

class FeatureFlagProvider: ObservableObject {
    @Published private(set) var flags: [FeatureFlagType: Bool] = [
        .supportEUR: false
    ]

    /// Returns a publisher that emits the value of a specific feature flag
    func publisher(for flag: FeatureFlagType) -> AnyPublisher<Bool, Never> {
        $flags
            .map { $0[flag] ?? false }
            .removeDuplicates()
            .eraseToAnyPublisher()
    }

    /// Gets the current value of a feature flag synchronously
    func getValue(flag: FeatureFlagType) -> Bool {
        flags[flag] ?? false
    }

    /// Updates a feature flag value
    func update(flag: FeatureFlagType, newValue: Bool) {
        flags[flag] = newValue
    }
}

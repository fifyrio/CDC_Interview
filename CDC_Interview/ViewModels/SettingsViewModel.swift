//
//  SettingsViewModel.swift
//  CDC_Interview
//
//  Created by 吴伟 on 12/4/25.
//

import Foundation
import Combine

class SettingsViewModel: ObservableObject {
    @Published var supportEUR: Bool = false {
        didSet {
            featureFlagProvider.update(flag: .supportEUR, newValue: supportEUR)
        }
    }

    let featureFlagProvider: FeatureFlagProvider

    init(featureFlagProvider: FeatureFlagProvider? = nil) {
        self.featureFlagProvider = featureFlagProvider ?? Dependency.shared.resolve(FeatureFlagProvider.self)!
        self.supportEUR = self.featureFlagProvider.getValue(flag: .supportEUR)
    }
}

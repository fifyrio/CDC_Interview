//
//  SettingsView.swift
//  CDC_Interview
//
//  Created by 吴伟 on 12/4/25.
//

import SwiftUI
import UIKit

typealias SettingViewController = UIHostingController<SettingsView>

struct SettingsView: View {
    @StateObject var viewModel: SettingsViewModel

    init(viewModel: SettingsViewModel? = nil) {
        _viewModel = StateObject(wrappedValue: viewModel ?? SettingsViewModel())
    }

    var body: some View {
        VStack {
            Toggle("Support EUR", isOn: $viewModel.supportEUR)
        }
    }
}

#Preview {
    SettingsView()
}

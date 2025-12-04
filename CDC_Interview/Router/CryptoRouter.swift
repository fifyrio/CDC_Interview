//
//  CryptoRouter.swift
//  CDC_Interview
//
//  Created by 吴伟 on 12/4/25.
//

import SwiftUI

// MARK: - Router Architecture

enum CryptoRoute: Hashable {
    case detail(any CryptoDetailDisplayable)

    static func == (lhs: CryptoRoute, rhs: CryptoRoute) -> Bool {
        switch (lhs, rhs) {
        case (.detail(let lhsVM), .detail(let rhsVM)):
            return AnyHashable(lhsVM) == AnyHashable(rhsVM)
        }
    }

    func hash(into hasher: inout Hasher) {
        switch self {
        case .detail(let viewModel):
            hasher.combine(AnyHashable(viewModel))
        }
    }
}

@MainActor
class CryptoRouter: ObservableObject {
    @Published var path = NavigationPath()

    func navigate(to route: CryptoRoute) {
        path.append(route)
    }

    func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    func popToRoot() {
        path = NavigationPath()
    }

    @ViewBuilder
    func destination(for route: CryptoRoute) -> some View {
        switch route {
        case .detail(let viewModel):
            CryptoDetailView(viewModel: viewModel)
        }
    }
}

// MARK: - Detail View Protocol

protocol CryptoDetailDisplayable: Hashable {
    var tokenName: String { get }
    var usdPrice: Decimal { get }
    var eurPrice: Decimal? { get }
    var supportEUR: Bool { get }
}

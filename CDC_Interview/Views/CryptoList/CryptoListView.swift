//
//  CryptoListView.swift
//  CDC_Interview
//
//  Created by 吴伟 on 12/4/25.
//

import SwiftUI

struct CryptoListView: View {
    @StateObject private var viewModel: ListViewModel
    @StateObject private var router: CryptoRouter

    init(viewModel: ListViewModel? = nil, router: CryptoRouter? = nil) {
        let dependency = Dependency.shared
        _viewModel = StateObject(wrappedValue: viewModel ?? ListViewModel())
        _router = StateObject(wrappedValue: router ?? dependency.resolve(CryptoRouter.self) ?? CryptoRouter())
    }

    var body: some View {
        NavigationStack(path: $router.path) {
            VStack {
                TextField("Search for a token", text: $viewModel.searchText)
                    .padding(8)
                List(viewModel.displayItems, id: \.id) { priceItem in
                    Button {
                        viewModel.didSelectItem(priceItem)
                    } label: {
                        CryptoListItemView(priceItem: priceItem)
                    }
                    .buttonStyle(.plain)
                }
            }
            .navigationDestination(for: CryptoRoute.self) { route in
                router.destination(for: route)
            }
            .task {
                await viewModel.fetchItems()
            }
        }
        .environmentObject(router)
    }
}

#Preview {
    CryptoListView()
}

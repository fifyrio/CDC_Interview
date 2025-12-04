//
//  CryptoDetailView.swift
//  CDC_Interview
//
//  Created by 吴伟 on 12/4/25.
//

import SwiftUI

// MARK: - Detail View

struct CryptoDetailView: View {
    private let formatter = CryptoFormatter.shared
    let viewModel: any CryptoDetailDisplayable

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            priceSection
            Spacer()
        }
        .padding()
        .navigationTitle(viewModel.tokenName)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var priceSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            priceRow(label: "USD", value: viewModel.usdPrice)

            if viewModel.supportEUR, let eurPrice = viewModel.eurPrice {
                priceRow(label: "EUR", value: eurPrice)
            }
        }
    }

    private func priceRow(label: String, value: Decimal) -> some View {
        HStack {
            Text(label + ":")
                .font(.body)
                .foregroundColor(.secondary)
            Text(formatter.format(value: value, decimalPlaces: 2))
                .font(.title2)
                .fontWeight(.semibold)
        }
    }
}

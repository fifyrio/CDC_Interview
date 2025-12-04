//
//  CryptoListItemView.swift
//  CDC_Interview
//
//  Created by 吴伟 on 12/4/25.
//

import SwiftUI

struct CryptoListItemView: View {
    private let formatter = CryptoFormatter.shared
    let priceItem: any PriceItemViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(priceItem.name)
                .font(.headline)
            Text(formattedPrice)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }

    private var formattedPrice: String {
        let usdFormatted = formatter.format(value: priceItem.usdPrice, decimalPlaces: 2)

        if let eur = priceItem.eurPrice {
            let eurFormatted = formatter.format(value: eur, decimalPlaces: 2)
            return "USD: \(usdFormatted) EUR: \(eurFormatted)"
        }

        return "Price: \(usdFormatted)"
    }
}

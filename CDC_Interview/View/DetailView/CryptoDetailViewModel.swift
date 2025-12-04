//
//  CryptoDetailViewModel.swift
//  CDC_Interview
//
//  Created by 吴伟 on 12/4/25.
//

import Foundation

struct CryptoDetailViewModel: CryptoDetailDisplayable {
    let tokenName: String
    let usdPrice: Decimal
    let eurPrice: Decimal?
    let supportEUR: Bool

    init(from priceItem: any PriceItemViewModel, supportEUR: Bool) {
        self.tokenName = priceItem.name
        self.usdPrice = priceItem.usdPrice
        self.eurPrice = priceItem.eurPrice
        self.supportEUR = supportEUR
    }

    init(tokenName: String, usdPrice: Decimal, eurPrice: Decimal?, supportEUR: Bool) {
        self.tokenName = tokenName
        self.usdPrice = usdPrice
        self.eurPrice = eurPrice
        self.supportEUR = supportEUR
    }
}

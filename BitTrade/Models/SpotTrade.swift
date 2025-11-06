//
//  SpotTrade.swift
//  BitTrade
//

import Foundation

struct SpotTrade: Identifiable {
    let id = UUID()
    var symbol: String
    var direction: TradeDirection
    var price: Double
    var amount: Double
    var fee: Double
    var total: Double
    var date: Date
    
    init(
        symbol: String = "",
        direction: TradeDirection = .long,
        price: Double = 0,
        amount: Double = 0,
        fee: Double = 0,
        total: Double = 0,
        date: Date = Date()
    ) {
        self.symbol = symbol
        self.direction = direction
        self.price = price
        self.amount = amount
        self.fee = fee
        self.total = total
        self.date = date
    }
}

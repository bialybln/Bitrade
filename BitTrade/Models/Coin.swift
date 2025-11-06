//
//  Coin.swift
//  BitTrade
//

import Foundation

struct Coin: Identifiable, Codable {
    let id: String
    let symbol: String
    let name: String
    var price: Double
    var change24h: Double
    var marketCap: Double
    var volume: Double
    var sparklineData: [Double]
    var high24h: Double
    var low24h: Double
    
    var isPositiveChange: Bool {
        change24h >= 0
    }
    
    init(
        id: String,
        symbol: String,
        name: String,
        price: Double,
        change24h: Double,
        marketCap: Double,
        volume: Double,
        sparklineData: [Double] = [],
        high24h: Double,
        low24h: Double
    ) {
        self.id = id
        self.symbol = symbol
        self.name = name
        self.price = price
        self.change24h = change24h
        self.marketCap = marketCap
        self.volume = volume
        self.sparklineData = sparklineData
        self.high24h = high24h
        self.low24h = low24h
    }
}

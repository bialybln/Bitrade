//
//  FuturesPosition.swift
//  BitTrade
//

import Foundation

struct FuturesPosition: Identifiable {
    let id = UUID()
    var symbol: String
    var direction: TradeDirection
    var entryPrice: Double
    var size: Double
    var leverage: Int
    var stopLoss: Double
    var takeProfits: [TakeProfitLevel]
    var riskAmount: Double
    var potentialProfit: Double
    var riskReward: Double
    var liquidationPrice: Double
    
    init(
        symbol: String = "",
        direction: TradeDirection = .long,
        entryPrice: Double = 0,
        size: Double = 0,
        leverage: Int = 1,
        stopLoss: Double = 0,
        takeProfits: [TakeProfitLevel] = [],
        riskAmount: Double = 0,
        potentialProfit: Double = 0,
        riskReward: Double = 0,
        liquidationPrice: Double = 0
    ) {
        self.symbol = symbol
        self.direction = direction
        self.entryPrice = entryPrice
        self.size = size
        self.leverage = leverage
        self.stopLoss = stopLoss
        self.takeProfits = takeProfits
        self.riskAmount = riskAmount
        self.potentialProfit = potentialProfit
        self.riskReward = riskReward
        self.liquidationPrice = liquidationPrice
    }
}

struct TakeProfitLevel: Identifiable {
    let id = UUID()
    var price: Double
    var percentage: Double
    
    init(price: Double, percentage: Double = 100) {
        self.price = price
        self.percentage = percentage
    }
}

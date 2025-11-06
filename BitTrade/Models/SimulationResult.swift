//
//  SimulationResult.swift
//  BitTrade
//

import Foundation

struct SimulationResult: Identifiable {
    let id = UUID()
    let scenario: String
    let initialBalance: Double
    let finalBalance: Double
    let totalPnL: Double
    let winRate: Double
    let totalTrades: Int
    let avgRR: Double
    let maxDrawdown: Double
    let chartData: [(Date, Double)]
    
    init(
        scenario: String,
        initialBalance: Double,
        finalBalance: Double,
        totalPnL: Double,
        winRate: Double,
        totalTrades: Int,
        avgRR: Double,
        maxDrawdown: Double,
        chartData: [(Date, Double)] = []
    ) {
        self.scenario = scenario
        self.initialBalance = initialBalance
        self.finalBalance = finalBalance
        self.totalPnL = totalPnL
        self.winRate = winRate
        self.totalTrades = totalTrades
        self.avgRR = avgRR
        self.maxDrawdown = maxDrawdown
        self.chartData = chartData
    }
}

struct SimulationParameters {
    var riskPerTrade: Double
    var winRate: Double
    var avgRR: Double
    var numberOfTrades: Int
    var startingBalance: Double
    
    init(
        riskPerTrade: Double = 1.0,
        winRate: Double = 60.0,
        avgRR: Double = 2.0,
        numberOfTrades: Int = 100,
        startingBalance: Double = 10000
    ) {
        self.riskPerTrade = riskPerTrade
        self.winRate = winRate
        self.avgRR = avgRR
        self.numberOfTrades = numberOfTrades
        self.startingBalance = startingBalance
    }
}

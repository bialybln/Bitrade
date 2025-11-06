//
//  SpotViewModel.swift
//  BitTrade
//

import Foundation
import SwiftUI
import Combine

@MainActor
final class SpotViewModel: ObservableObject {
    
    @Published var symbol: String = "BTC/USDT"
    @Published var direction: TradeDirection = .long
    @Published var price: String = ""
    @Published var amount: String = ""
    @Published var fee: Double = 0.1
    
    @Published var total: Double = 0
    @Published var totalWithFee: Double = 0
    @Published var showSuccessAlert = false
    
    func calculateTotal() {
        guard
            let priceValue = Double(price.replacingOccurrences(of: ",", with: ".")),
            let amountValue = Double(amount.replacingOccurrences(of: ",", with: "."))
        else {
            total = 0
            totalWithFee = 0
            return
        }
        
        total = priceValue * amountValue
        let feeAmount = total * (fee / 100)
        totalWithFee = total + feeAmount
    }
    
    func saveToHistory() {
        guard
            let priceValue = Double(price.replacingOccurrences(of: ",", with: ".")),
            let amountValue = Double(amount.replacingOccurrences(of: ",", with: "."))
        else { return }
        
        let trade = Trade(
            symbol: symbol,
            type: .spot,
            direction: direction,
            entryPrice: priceValue,
            exitPrice: nil,
            size: amountValue,
            leverage: 1,
            stopLoss: nil,
            takeProfits: [],
            pnl: 0,
            riskReward: 0,
            date: Date(),
            notes: "Transakcja Spot \(direction.rawValue)"
        )
        
        DataManager.shared.saveTrade(trade)
        showSuccessAlert = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            self.resetForm()
        }
    }
    
    func resetForm() {
        price = ""
        amount = ""
        total = 0
        totalWithFee = 0
    }
}

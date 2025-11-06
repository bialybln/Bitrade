//
//  BalanceViewModel.swift
//  BitTrade
//

import Foundation
import SwiftUI
import Combine

@MainActor
final class BalanceViewModel: ObservableObject {
    
    @Published var currentBalance: Double = 0
    @Published var totalPnL: Double = 0
    @Published var selectedPeriod: StatisticsPeriod = .days30
    @Published var balanceHistory: [(Date, Double)] = []
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        calculateBalance()
        
        // Nasłuchuj zmian w DataManager
        DataManager.shared.$trades
            .sink { [weak self] _ in
                self?.calculateBalance()
            }
            .store(in: &cancellables)
    }
    
    func calculateBalance() {
        currentBalance = DataManager.shared.getCurrentBalance()
        totalPnL = DataManager.shared.calculateTotalPnL(for: selectedPeriod)
        balanceHistory = DataManager.shared.getBalanceHistory(for: selectedPeriod)
        
        print("💰 BalanceViewModel: Balance = \(currentBalance), P&L = \(totalPnL)")
    }
    
    func refresh() {
        calculateBalance()
    }
}

//
//  StatisticsViewModel.swift
//  BitTrade
//

import Foundation
import SwiftUI
import Combine

@MainActor
final class StatisticsViewModel: ObservableObject {
    
    @Published var selectedPeriod: StatisticsPeriod = .days30
    @Published var winRate: Double = 0
    @Published var totalPnL: Double = 0
    @Published var avgRR: Double = 0
    @Published var expectancy: Double = 0
    @Published var maxDrawdown: Double = 0
    @Published var totalTrades: Int = 0
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        calculateStats()
        
        // Nasłuchuj zmian w DataManager
        DataManager.shared.$trades
            .sink { [weak self] _ in
                self?.calculateStats()
            }
            .store(in: &cancellables)
    }
    
    func calculateStats() {
        let dataManager = DataManager.shared
        
        winRate = dataManager.calculateWinRate(for: selectedPeriod)
        totalPnL = dataManager.calculateTotalPnL(for: selectedPeriod)
        avgRR = dataManager.calculateAverageRR(for: selectedPeriod)
        expectancy = dataManager.calculateExpectancy(for: selectedPeriod)
        maxDrawdown = dataManager.calculateMaxDrawdown(for: selectedPeriod)
        totalTrades = filterTrades(for: selectedPeriod).count
        
        print("📈 StatisticsViewModel: WinRate=\(winRate)%, Trades=\(totalTrades)")
    }
    
    private func filterTrades(for period: StatisticsPeriod) -> [Trade] {
        guard period != .all else { return DataManager.shared.trades }
        
        let calendar = Calendar.current
        let now = Date()
        
        let startDate: Date
        switch period {
        case .days7:
            startDate = calendar.date(byAdding: .day, value: -7, to: now) ?? now
        case .days30:
            startDate = calendar.date(byAdding: .day, value: -30, to: now) ?? now
        case .days90:
            startDate = calendar.date(byAdding: .day, value: -90, to: now) ?? now
        case .all:
            return DataManager.shared.trades
        }
        
        return DataManager.shared.trades.filter { $0.date >= startDate }
    }
}

//
//  TradesViewModel.swift
//  BitTrade
//

import Foundation
import SwiftUI
import Combine

@MainActor
final class TradesViewModel: ObservableObject {
    
    @Published var trades: [Trade] = []
    @Published var selectedFilter: TradeFilter = .all
    @Published var selectedTrade: Trade?
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        loadTrades()
        
        // Nasłuchuj zmian w DataManager
        DataManager.shared.$trades
            .sink { [weak self] _ in
                self?.loadTrades()
            }
            .store(in: &cancellables)
    }
    
    func loadTrades() {
        trades = DataManager.shared.trades
        print("📊 TradesViewModel: Loaded \(trades.count) trades")
    }
    
    var filteredTrades: [Trade] {
        switch selectedFilter {
        case .all:
            return trades
        case .futures:
            return trades.filter { $0.type == .futures }
        case .spot:
            return trades.filter { $0.type == .spot }
        case .profit:
            return trades.filter { $0.pnl > 0 }
        case .loss:
            return trades.filter { $0.pnl < 0 }
        }
    }
    
    func deleteTrade(_ trade: Trade) {
        DataManager.shared.deleteTrade(trade)
    }
}

enum TradeFilter: String, CaseIterable {
    case all = "Wszystkie"
    case futures = "Futures"
    case spot = "Spot"
    case profit = "Zyski"
    case loss = "Straty"
}

//
//  MarketViewModel.swift
//  BitTrade
//

import Foundation
import SwiftUI
import Combine

@MainActor
final class MarketViewModel: ObservableObject {
    @Published var coins: [Coin] = []
    @Published var isLoading = false
    @Published var selectedInterval: ChartInterval = .day1
    
    init() {
        Task { await loadMarkets() }
    }
    
    func loadMarkets() async {
        isLoading = true
        await MarketService.shared.fetchCoins()
        coins = MarketService.shared.coins
        isLoading = false
    }
    
    func refresh() async {
        await loadMarkets()
    }
    
    var topMovers: [Coin] {
        MarketService.shared.topMovers
    }
    
    var favoriteCoins: [Coin] {
        MarketService.shared.favoriteCoins
    }
    
    func toggleFavorite(_ coin: Coin) {
        MarketService.shared.toggleFavorite(coin.id)
    }
    
    func isFavorite(_ coin: Coin) -> Bool {
        MarketService.shared.isFavorite(coin.id)
    }
}

enum ChartInterval: String, CaseIterable {
    case hour1 = "1H"
    case hour4 = "4H"
    case day1 = "1D"
    case day7 = "7D"
    case day30 = "30D"
    case day90 = "90D"
}

//
//  MarketService.swift
//  BitTrade
//

import Foundation
import SwiftUI
import Combine

final class MarketService: ObservableObject {
    
    static let shared = MarketService()
    
    @Published var coins: [Coin] = []
    @Published var isLoading = false
    @Published var favoriteIDs: Set<String> = []
    
    private var cancellables = Set<AnyCancellable>()
    private var updateTimer: Timer?
    
    private let useMockData = true
    
    private init() {
        loadFavorites()
        startAutoUpdate()
    }
    
    // MARK: - Fetch Coins
    
    func fetchCoins() async {
        await MainActor.run {
            isLoading = true
        }
        
        if useMockData {
            try? await Task.sleep(nanoseconds: 800_000_000)
            
            await MainActor.run {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                    self.coins = MockData.sampleCoins
                    self.isLoading = false
                }
            }
        }
    }
    
    // MARK: - Auto Update
    
    private func startAutoUpdate() {
        updateTimer = Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { [weak self] _ in
            Task {
                await self?.fetchCoins()
            }
        }
    }
    
    func stopAutoUpdate() {
        updateTimer?.invalidate()
        updateTimer = nil
    }
    
    // MARK: - Favorites
    
    func toggleFavorite(_ coinID: String) {
        if favoriteIDs.contains(coinID) {
            favoriteIDs.remove(coinID)
        } else {
            favoriteIDs.insert(coinID)
        }
        saveFavorites()
    }
    
    func isFavorite(_ coinID: String) -> Bool {
        favoriteIDs.contains(coinID)
    }
    
    private func loadFavorites() {
        if let data = UserDefaults.standard.data(forKey: "FavoriteCoins"),
           let decoded = try? JSONDecoder().decode(Set<String>.self, from: data) {
            favoriteIDs = decoded
        }
    }
    
    private func saveFavorites() {
        if let encoded = try? JSONEncoder().encode(favoriteIDs) {
            UserDefaults.standard.set(encoded, forKey: "FavoriteCoins")
        }
    }
    
    // MARK: - Helpers
    
    func getCoin(by id: String) -> Coin? {
        coins.first { $0.id == id }
    }
    
    var topMovers: [Coin] {
        coins.sorted { abs($0.change24h) > abs($1.change24h) }.prefix(3).map { $0 }
    }
    
    var favoriteCoins: [Coin] {
        coins.filter { favoriteIDs.contains($0.id) }
    }
}

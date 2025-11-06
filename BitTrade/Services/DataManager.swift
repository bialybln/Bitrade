//
//  DataManager.swift
//  BitTrade
//

import Foundation
import SwiftUI
import Combine

enum StatisticsPeriod: String, CaseIterable {
    case days7 = "7 dni"
    case days30 = "30 dni"
    case days90 = "90 dni"
    case all = "Wszystkie"
}

@MainActor
final class DataManager: ObservableObject {
    
    static let shared = DataManager()
    
    @Published var trades: [Trade] = []
    @Published var goals: [Goal] = []
    @Published var habits: [HabitTracker] = []
    @Published var settings: UserSettings = UserSettings()
    
    private let tradesKey = "SavedTrades"
    private let goalsKey = "SavedGoals"
    private let habitsKey = "SavedHabits"
    private let settingsKey = "UserSettings"
    
    private init() {
        print("🔧 DataManager initialized")
        loadData()
    }
    
    // MARK: - Load Data
    
    func loadData() {
        loadTrades()
        loadGoals()
        loadHabits()
        loadSettings()
        
        print("📊 Data loaded:")
        print("   - Trades: \(trades.count)")
        print("   - Goals: \(goals.count)")
        print("   - Habits: \(habits.count)")
        print("   - Balance: \(getCurrentBalance())")
    }
    
    private func loadTrades() {
        if let data = UserDefaults.standard.data(forKey: tradesKey),
           let decoded = try? JSONDecoder().decode([Trade].self, from: data) {
            trades = decoded.sorted { $0.date > $1.date }
            print("✅ Loaded \(trades.count) trades from UserDefaults")
        } else {
            trades = []
            print("⚠️ No trades found in UserDefaults")
        }
    }
    
    private func loadGoals() {
        if let data = UserDefaults.standard.data(forKey: goalsKey),
           let decoded = try? JSONDecoder().decode([Goal].self, from: data) {
            goals = decoded.sorted { $0.createdAt > $1.createdAt }
        } else {
            goals = []
        }
    }
    
    private func loadHabits() {
        if let data = UserDefaults.standard.data(forKey: habitsKey),
           let decoded = try? JSONDecoder().decode([HabitTracker].self, from: data) {
            habits = decoded.sorted { $0.date > $1.date }
        } else {
            habits = []
        }
    }
    
    private func loadSettings() {
        if let data = UserDefaults.standard.data(forKey: settingsKey),
           let decoded = try? JSONDecoder().decode(UserSettings.self, from: data) {
            settings = decoded
        }
    }
    
    // MARK: - Save Methods
    
    func saveTrade(_ trade: Trade) {
        print("💾 Saving trade: \(trade.symbol) P&L: \(trade.pnl)")
        
        trades.insert(trade, at: 0)
        
        if let encoded = try? JSONEncoder().encode(trades) {
            UserDefaults.standard.set(encoded, forKey: tradesKey)
            print("✅ Trade saved! Total trades: \(trades.count)")
            print("💰 New balance: \(getCurrentBalance())")
        } else {
            print("❌ Failed to encode trades")
        }
        
        objectWillChange.send()
        NotificationCenter.default.post(name: NSNotification.Name("TradeAdded"), object: nil)
        print("📢 Sent TradeAdded notification")
    }
    
    func deleteTrade(_ trade: Trade) {
        trades.removeAll { $0.id == trade.id }
        
        if let encoded = try? JSONEncoder().encode(trades) {
            UserDefaults.standard.set(encoded, forKey: tradesKey)
        }
        
        objectWillChange.send()
        NotificationCenter.default.post(name: NSNotification.Name("TradeAdded"), object: nil)
    }
    
    func saveGoal(_ goal: Goal) {
        goals.insert(goal, at: 0)
        
        if let encoded = try? JSONEncoder().encode(goals) {
            UserDefaults.standard.set(encoded, forKey: goalsKey)
        }
        
        objectWillChange.send()
    }
    
    func deleteGoal(_ goal: Goal) {
        goals.removeAll { $0.id == goal.id }
        
        if let encoded = try? JSONEncoder().encode(goals) {
            UserDefaults.standard.set(encoded, forKey: goalsKey)
        }
        
        objectWillChange.send()
    }
    
    func saveHabit(_ habit: HabitTracker) {
        if let index = habits.firstIndex(where: { $0.id == habit.id }) {
            habits[index] = habit
        } else {
            habits.insert(habit, at: 0)
        }
        
        if let encoded = try? JSONEncoder().encode(habits) {
            UserDefaults.standard.set(encoded, forKey: habitsKey)
        }
        
        objectWillChange.send()
    }
    
    func saveSettings(_ settings: UserSettings) {
        self.settings = settings
        
        if let encoded = try? JSONEncoder().encode(settings) {
            UserDefaults.standard.set(encoded, forKey: settingsKey)
        }
        
        objectWillChange.send()
    }
    
    // MARK: - Statistics
    
    func calculateWinRate(for period: StatisticsPeriod = .all) -> Double {
        let filteredTrades = filterTrades(for: period)
        guard !filteredTrades.isEmpty else { return 0 }
        
        let wins = filteredTrades.filter { $0.pnl > 0 }.count
        return Double(wins) / Double(filteredTrades.count) * 100
    }
    
    func calculateTotalPnL(for period: StatisticsPeriod = .all) -> Double {
        let filteredTrades = filterTrades(for: period)
        return filteredTrades.reduce(0) { $0 + $1.pnl }
    }
    
    func calculateAverageRR(for period: StatisticsPeriod = .all) -> Double {
        let filteredTrades = filterTrades(for: period).filter { $0.riskReward > 0 }
        guard !filteredTrades.isEmpty else { return 0 }
        
        let sum = filteredTrades.reduce(0.0) { $0 + $1.riskReward }
        return sum / Double(filteredTrades.count)
    }
    
    func calculateExpectancy(for period: StatisticsPeriod = .all) -> Double {
        let filteredTrades = filterTrades(for: period)
        guard !filteredTrades.isEmpty else { return 0 }
        
        let winRate = calculateWinRate(for: period) / 100
        let avgWin = filteredTrades.filter { $0.pnl > 0 }.reduce(0.0) { $0 + $1.pnl } / Double(max(1, filteredTrades.filter { $0.pnl > 0 }.count))
        let avgLoss = abs(filteredTrades.filter { $0.pnl < 0 }.reduce(0.0) { $0 + $1.pnl }) / Double(max(1, filteredTrades.filter { $0.pnl < 0 }.count))
        
        return (winRate * avgWin) - ((1 - winRate) * avgLoss)
    }
    
    func calculateMaxDrawdown(for period: StatisticsPeriod = .all) -> Double {
        let filteredTrades = filterTrades(for: period)
        guard !filteredTrades.isEmpty else { return 0 }
        
        var peak = settings.initialBalance
        var maxDD: Double = 0
        var running = settings.initialBalance
        
        for trade in filteredTrades.sorted(by: { $0.date < $1.date }) {
            running += trade.pnl
            
            if running > peak {
                peak = running
            }
            
            let drawdown = ((peak - running) / peak) * 100
            if drawdown > maxDD {
                maxDD = drawdown
            }
        }
        
        return maxDD
    }
    
    func getCurrentBalance() -> Double {
        let totalPnL = trades.reduce(0) { $0 + $1.pnl }
        return settings.initialBalance + totalPnL
    }
    
    func getBalanceHistory(for period: StatisticsPeriod = .all) -> [(Date, Double)] {
        let filteredTrades = filterTrades(for: period).sorted { $0.date < $1.date }
        
        var history: [(Date, Double)] = []
        var balance = settings.initialBalance
        
        if let firstDate = filteredTrades.first?.date {
            history.append((Calendar.current.date(byAdding: .day, value: -1, to: firstDate) ?? firstDate, balance))
        }
        
        for trade in filteredTrades {
            balance += trade.pnl
            history.append((trade.date, balance))
        }
        
        return history
    }
    
    private func filterTrades(for period: StatisticsPeriod) -> [Trade] {
        guard period != .all else { return trades }
        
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
            return trades
        }
        
        return trades.filter { $0.date >= startDate }
    }
    
    // MARK: - Export/Import
    
    func exportToJSON() -> Data? {
        let exportData: [String: Any] = [
            "trades": trades.map { $0.toDictionary() },
            "goals": goals.map { $0.toDictionary() },
            "settings": settings.toDictionary(),
            "exportDate": ISO8601DateFormatter().string(from: Date())
        ]
        
        return try? JSONSerialization.data(withJSONObject: exportData, options: .prettyPrinted)
    }
    
    func importFromJSON(_ data: Data) throws {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw NSError(domain: "DataManager", code: 1)
        }
        
        if let tradesData = json["trades"] as? [[String: Any]] {
            for dict in tradesData {
                if let trade = Trade.fromDictionary(dict) {
                    saveTrade(trade)
                }
            }
        }
    }
    
    // MARK: - Seed Mock Data
    
    func seedMockData() {
        print("🌱 Seeding mock data...")
        
        trades = []
        goals = []
        habits = []
        
        MockData.sampleTrades.forEach { saveTrade($0) }
        MockData.sampleGoals.forEach { saveGoal($0) }
        MockData.sampleHabits.forEach { saveHabit($0) }
        
        print("✅ Mock data seeded")
    }
}

//
//  MockData.swift
//  BitTrade
//

import Foundation
import SwiftUI

struct MockData {
    
    // MARK: - Sample Trades
    
    static let sampleTrades: [Trade] = [
        Trade(
            id: UUID(),
            symbol: "BTC/USDT",
            type: .futures,
            direction: .long,
            entryPrice: 42000,
            exitPrice: 44500,
            size: 0.5,
            leverage: 10,
            stopLoss: 41000,
            takeProfits: [43000, 44000, 45000],
            pnl: 1250,
            riskReward: 2.5,
            date: Calendar.current.date(byAdding: .day, value: -5, to: Date())!,
            notes: "Wybicie powyżej oporu 42k"
        ),
        Trade(
            id: UUID(),
            symbol: "ETH/USDT",
            type: .spot,
            direction: .long,
            entryPrice: 2200,
            exitPrice: 2350,
            size: 5,
            leverage: 1,
            stopLoss: nil,
            takeProfits: [],
            pnl: 750,
            riskReward: 0,
            date: Calendar.current.date(byAdding: .day, value: -3, to: Date())!,
            notes: "Zakup na długoterminowy portfel"
        ),
        Trade(
            id: UUID(),
            symbol: "SOL/USDT",
            type: .futures,
            direction: .short,
            entryPrice: 105,
            exitPrice: 98,
            size: 20,
            leverage: 5,
            stopLoss: 108,
            takeProfits: [102, 100, 95],
            pnl: 700,
            riskReward: 2.3,
            date: Calendar.current.date(byAdding: .day, value: -2, to: Date())!,
            notes: "Short po odrzuceniu od 110"
        ),
        Trade(
            id: UUID(),
            symbol: "BTC/USDT",
            type: .futures,
            direction: .long,
            entryPrice: 43500,
            exitPrice: 43200,
            size: 0.3,
            leverage: 10,
            stopLoss: 43000,
            takeProfits: [],
            pnl: -300,
            riskReward: 1.0,
            date: Calendar.current.date(byAdding: .day, value: -1, to: Date())!,
            notes: "Stop loss hit"
        ),
        Trade(
            id: UUID(),
            symbol: "ETH/USDT",
            type: .futures,
            direction: .long,
            entryPrice: 2280,
            exitPrice: 2420,
            size: 8,
            leverage: 5,
            stopLoss: 2220,
            takeProfits: [2350, 2400, 2450],
            pnl: 1120,
            riskReward: 2.33,
            date: Date(),
            notes: "Świetny breakout"
        )
    ]
    
    // MARK: - Sample Goals
    
    static let sampleGoals: [Goal] = [
        Goal(
            id: UUID(),
            title: "Zarobić $10,000",
            targetAmount: 10000,
            currentAmount: 3520,
            deadline: Calendar.current.date(byAdding: .month, value: 3, to: Date())!,
            category: .profit,
            createdAt: Calendar.current.date(byAdding: .month, value: -1, to: Date())!
        ),
        Goal(
            id: UUID(),
            title: "Osiągnąć 70% win rate",
            targetAmount: 70,
            currentAmount: 62,
            deadline: Calendar.current.date(byAdding: .month, value: 2, to: Date())!,
            category: .winRate,
            createdAt: Calendar.current.date(byAdding: .weekOfYear, value: -2, to: Date())!
        ),
        Goal(
            id: UUID(),
            title: "Wykonać 100 transakcji",
            targetAmount: 100,
            currentAmount: 47,
            deadline: Calendar.current.date(byAdding: .month, value: 6, to: Date())!,
            category: .trades,
            createdAt: Calendar.current.date(byAdding: .month, value: -2, to: Date())!
        )
    ]
    
    // MARK: - Sample Habits
    
    static let sampleHabits: [HabitTracker] = [
        HabitTracker(
            id: UUID(),
            title: "Max 3 trade'y dziennie",
            type: .maxTrades,
            targetValue: 3,
            currentValue: 2,
            date: Date(),
            completed: false
        ),
        HabitTracker(
            id: UUID(),
            title: "Tylko między 9:00 - 17:00",
            type: .tradingHours,
            targetValue: 0,
            currentValue: 0,
            date: Date(),
            completed: true
        ),
        HabitTracker(
            id: UUID(),
            title: "Przegląd dzienny o 20:00",
            type: .dailyReview,
            targetValue: 1,
            currentValue: 1,
            date: Date(),
            completed: true
        )
    ]
    
    // MARK: - Sample News
    
    static let sampleNews: [NewsArticle] = [
        NewsArticle(
            id: UUID(),
            title: "Bitcoin przekracza $45,000 po decyzji Fed",
            source: "BeInCrypto",
            url: "https://beincrypto.com",
            imageURL: "https://picsum.photos/400/200?random=1",
            publishedAt: Calendar.current.date(byAdding: .hour, value: -2, to: Date())!,
            summary: "Cena Bitcoina wzrosła o 5% po ogłoszeniu decyzji Rezerwy Federalnej o utrzymaniu stóp procentowych..."
        ),
        NewsArticle(
            id: UUID(),
            title: "Ethereum 2.0: Nowa era dla ETH",
            source: "CoinDesk",
            url: "https://coindesk.com",
            imageURL: "https://picsum.photos/400/200?random=2",
            publishedAt: Calendar.current.date(byAdding: .hour, value: -5, to: Date())!,
            summary: "Upgrade Ethereum do wersji 2.0 przynosi znaczące usprawnienia w skalowalności i efektywności..."
        ),
        NewsArticle(
            id: UUID(),
            title: "Solana osiąga rekordową liczbę transakcji",
            source: "CoinTelegraph",
            url: "https://cointelegraph.com",
            imageURL: "https://picsum.photos/400/200?random=3",
            publishedAt: Calendar.current.date(byAdding: .hour, value: -8, to: Date())!,
            summary: "Sieć Solana przetworzyła ponad 50 milionów transakcji w ciągu ostatnich 24 godzin..."
        ),
        NewsArticle(
            id: UUID(),
            title: "SEC odkłada decyzję ws. Bitcoin ETF",
            source: "BeInCrypto",
            url: "https://beincrypto.com",
            imageURL: "https://picsum.photos/400/200?random=4",
            publishedAt: Calendar.current.date(byAdding: .day, value: -1, to: Date())!,
            summary: "Komisja Papierów Wartościowych ponownie odkłada decyzję dotyczącą zatwierdzenia spot Bitcoin ETF..."
        ),
        NewsArticle(
            id: UUID(),
            title: "DeFi rośnie pomimo regulacji",
            source: "CoinDesk",
            url: "https://coindesk.com",
            imageURL: "https://picsum.photos/400/200?random=5",
            publishedAt: Calendar.current.date(byAdding: .day, value: -2, to: Date())!,
            summary: "Całkowita wartość zablokowana w protokołach DeFi przekroczyła $100 miliardów..."
        )
    ]
    
    // MARK: - Sample Coins
    
    static let sampleCoins: [Coin] = [
        Coin(
            id: "bitcoin",
            symbol: "BTC",
            name: "Bitcoin",
            price: 44250.50,
            change24h: 3.45,
            marketCap: 865_000_000_000,
            volume: 28_500_000_000,
            sparklineData: generateSparkline(basePrice: 44250, trend: .up),
            high24h: 44800,
            low24h: 42900
        ),
        Coin(
            id: "ethereum",
            symbol: "ETH",
            name: "Ethereum",
            price: 2385.75,
            change24h: -1.23,
            marketCap: 286_000_000_000,
            volume: 15_200_000_000,
            sparklineData: generateSparkline(basePrice: 2385, trend: .down),
            high24h: 2420,
            low24h: 2350
        ),
        Coin(
            id: "solana",
            symbol: "SOL",
            name: "Solana",
            price: 102.45,
            change24h: 5.67,
            marketCap: 45_000_000_000,
            volume: 3_200_000_000,
            sparklineData: generateSparkline(basePrice: 102, trend: .up),
            high24h: 105,
            low24h: 96
        )
    ]
    
    // MARK: - Helper: Generate Sparkline
    
    private static func generateSparkline(basePrice: Double, trend: Trend, count: Int = 24) -> [Double] {
        var data: [Double] = []
        var current = basePrice * 0.95
        
        for _ in 0..<count {
            let randomChange = Double.random(in: -0.02...0.03)
            let trendInfluence = trend == .up ? 0.005 : -0.005
            current *= (1 + randomChange + trendInfluence)
            data.append(current)
        }
        
        return data
    }
    
    enum Trend {
        case up, down
    }
}

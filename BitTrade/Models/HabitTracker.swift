//
//  HabitTracker.swift
//  BitTrade
//

import Foundation
import SwiftData

@Model
final class HabitTracker: Codable {
    var id: UUID
    var title: String
    var type: HabitType
    var targetValue: Double
    var currentValue: Double
    var date: Date
    var completed: Bool
    
    init(
        id: UUID = UUID(),
        title: String,
        type: HabitType,
        targetValue: Double,
        currentValue: Double = 0,
        date: Date = Date(),
        completed: Bool = false
    ) {
        self.id = id
        self.title = title
        self.type = type
        self.targetValue = targetValue
        self.currentValue = currentValue
        self.date = date
        self.completed = completed
    }
    
    var progress: Double {
        guard targetValue > 0 else { return completed ? 1.0 : 0.0 }
        return min(currentValue / targetValue, 1.0)
    }
    
    // MARK: - Codable
    
    enum CodingKeys: String, CodingKey {
        case id, title, type, targetValue, currentValue, date, completed
    }
    
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        type = try container.decode(HabitType.self, forKey: .type)
        targetValue = try container.decode(Double.self, forKey: .targetValue)
        currentValue = try container.decode(Double.self, forKey: .currentValue)
        date = try container.decode(Date.self, forKey: .date)
        completed = try container.decode(Bool.self, forKey: .completed)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(title, forKey: .title)
        try container.encode(type, forKey: .type)
        try container.encode(targetValue, forKey: .targetValue)
        try container.encode(currentValue, forKey: .currentValue)
        try container.encode(date, forKey: .date)
        try container.encode(completed, forKey: .completed)
    }
}

enum HabitType: String, Codable, CaseIterable {
    case maxTrades = "Maksymalna liczba trade'ów"
    case tradingHours = "Godziny handlu"
    case dailyReview = "Codzienny przegląd"
    case riskLimit = "Limit ryzyka"
    case journaling = "Dziennik tradingowy"
    case custom = "Własny"
}

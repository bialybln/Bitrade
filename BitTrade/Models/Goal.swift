//
//  Goal.swift
//  BitTrade
//

import Foundation
import SwiftData

@Model
final class Goal: Codable {
    var id: UUID
    var title: String
    var targetAmount: Double
    var currentAmount: Double
    var deadline: Date
    var category: GoalCategory
    var createdAt: Date
    var isCompleted: Bool
    
    init(
        id: UUID = UUID(),
        title: String,
        targetAmount: Double,
        currentAmount: Double = 0,
        deadline: Date,
        category: GoalCategory,
        createdAt: Date = Date(),
        isCompleted: Bool = false
    ) {
        self.id = id
        self.title = title
        self.targetAmount = targetAmount
        self.currentAmount = currentAmount
        self.deadline = deadline
        self.category = category
        self.createdAt = createdAt
        self.isCompleted = isCompleted
    }
    
    var progress: Double {
        guard targetAmount > 0 else { return 0 }
        return min(currentAmount / targetAmount, 1.0)
    }
    
    // MARK: - Codable
    
    enum CodingKeys: String, CodingKey {
        case id, title, targetAmount, currentAmount, deadline, category, createdAt, isCompleted
    }
    
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        targetAmount = try container.decode(Double.self, forKey: .targetAmount)
        currentAmount = try container.decode(Double.self, forKey: .currentAmount)
        deadline = try container.decode(Date.self, forKey: .deadline)
        category = try container.decode(GoalCategory.self, forKey: .category)
        createdAt = try container.decode(Date.self, forKey: .createdAt)
        isCompleted = try container.decode(Bool.self, forKey: .isCompleted)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(title, forKey: .title)
        try container.encode(targetAmount, forKey: .targetAmount)
        try container.encode(currentAmount, forKey: .currentAmount)
        try container.encode(deadline, forKey: .deadline)
        try container.encode(category, forKey: .category)
        try container.encode(createdAt, forKey: .createdAt)
        try container.encode(isCompleted, forKey: .isCompleted)
    }
    
    func toDictionary() -> [String: Any] {
        return [
            "id": id.uuidString,
            "title": title,
            "targetAmount": targetAmount,
            "currentAmount": currentAmount,
            "deadline": ISO8601DateFormatter().string(from: deadline),
            "category": category.rawValue,
            "createdAt": ISO8601DateFormatter().string(from: createdAt),
            "isCompleted": isCompleted
        ]
    }
    
    static func fromDictionary(_ dict: [String: Any]) -> Goal? {
        guard
            let idString = dict["id"] as? String,
            let id = UUID(uuidString: idString),
            let title = dict["title"] as? String,
            let targetAmount = dict["targetAmount"] as? Double,
            let currentAmount = dict["currentAmount"] as? Double,
            let deadlineString = dict["deadline"] as? String,
            let deadline = ISO8601DateFormatter().date(from: deadlineString),
            let categoryString = dict["category"] as? String,
            let category = GoalCategory(rawValue: categoryString),
            let createdAtString = dict["createdAt"] as? String,
            let createdAt = ISO8601DateFormatter().date(from: createdAtString),
            let isCompleted = dict["isCompleted"] as? Bool
        else {
            return nil
        }
        
        return Goal(
            id: id,
            title: title,
            targetAmount: targetAmount,
            currentAmount: currentAmount,
            deadline: deadline,
            category: category,
            createdAt: createdAt,
            isCompleted: isCompleted
        )
    }
}

enum GoalCategory: String, Codable, CaseIterable {
    case profit = "Zysk"
    case winRate = "Win Rate"
    case trades = "Liczba transakcji"
    case balance = "Bilans"
    case custom = "Własny"
}

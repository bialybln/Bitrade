//
//  Trade.swift
//  BitTrade
//

import Foundation
import SwiftData

@Model
final class Trade: Codable {
    var id: UUID
    var symbol: String
    var type: TradeType
    var direction: TradeDirection
    var entryPrice: Double
    var exitPrice: Double?
    var size: Double
    var leverage: Int
    var stopLoss: Double?
    var takeProfits: [Double]
    var pnl: Double
    var riskReward: Double
    var date: Date
    var notes: String
    
    init(
        id: UUID = UUID(),
        symbol: String,
        type: TradeType,
        direction: TradeDirection,
        entryPrice: Double,
        exitPrice: Double? = nil,
        size: Double,
        leverage: Int,
        stopLoss: Double? = nil,
        takeProfits: [Double] = [],
        pnl: Double = 0,
        riskReward: Double = 0,
        date: Date = Date(),
        notes: String = ""
    ) {
        self.id = id
        self.symbol = symbol
        self.type = type
        self.direction = direction
        self.entryPrice = entryPrice
        self.exitPrice = exitPrice
        self.size = size
        self.leverage = leverage
        self.stopLoss = stopLoss
        self.takeProfits = takeProfits
        self.pnl = pnl
        self.riskReward = riskReward
        self.date = date
        self.notes = notes
    }
    
    // MARK: - Codable
    
    enum CodingKeys: String, CodingKey {
        case id, symbol, type, direction, entryPrice, exitPrice
        case size, leverage, stopLoss, takeProfits, pnl, riskReward, date, notes
    }
    
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        symbol = try container.decode(String.self, forKey: .symbol)
        type = try container.decode(TradeType.self, forKey: .type)
        direction = try container.decode(TradeDirection.self, forKey: .direction)
        entryPrice = try container.decode(Double.self, forKey: .entryPrice)
        exitPrice = try container.decodeIfPresent(Double.self, forKey: .exitPrice)
        size = try container.decode(Double.self, forKey: .size)
        leverage = try container.decode(Int.self, forKey: .leverage)
        stopLoss = try container.decodeIfPresent(Double.self, forKey: .stopLoss)
        takeProfits = try container.decode([Double].self, forKey: .takeProfits)
        pnl = try container.decode(Double.self, forKey: .pnl)
        riskReward = try container.decode(Double.self, forKey: .riskReward)
        date = try container.decode(Date.self, forKey: .date)
        notes = try container.decode(String.self, forKey: .notes)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(symbol, forKey: .symbol)
        try container.encode(type, forKey: .type)
        try container.encode(direction, forKey: .direction)
        try container.encode(entryPrice, forKey: .entryPrice)
        try container.encodeIfPresent(exitPrice, forKey: .exitPrice)
        try container.encode(size, forKey: .size)
        try container.encode(leverage, forKey: .leverage)
        try container.encodeIfPresent(stopLoss, forKey: .stopLoss)
        try container.encode(takeProfits, forKey: .takeProfits)
        try container.encode(pnl, forKey: .pnl)
        try container.encode(riskReward, forKey: .riskReward)
        try container.encode(date, forKey: .date)
        try container.encode(notes, forKey: .notes)
    }
    
    func toDictionary() -> [String: Any] {
        return [
            "id": id.uuidString,
            "symbol": symbol,
            "type": type.rawValue,
            "direction": direction.rawValue,
            "entryPrice": entryPrice,
            "exitPrice": exitPrice as Any,
            "size": size,
            "leverage": leverage,
            "stopLoss": stopLoss as Any,
            "takeProfits": takeProfits,
            "pnl": pnl,
            "riskReward": riskReward,
            "date": ISO8601DateFormatter().string(from: date),
            "notes": notes
        ]
    }
    
    static func fromDictionary(_ dict: [String: Any]) -> Trade? {
        guard
            let idString = dict["id"] as? String,
            let id = UUID(uuidString: idString),
            let symbol = dict["symbol"] as? String,
            let typeString = dict["type"] as? String,
            let type = TradeType(rawValue: typeString),
            let directionString = dict["direction"] as? String,
            let direction = TradeDirection(rawValue: directionString),
            let entryPrice = dict["entryPrice"] as? Double,
            let size = dict["size"] as? Double,
            let leverage = dict["leverage"] as? Int,
            let pnl = dict["pnl"] as? Double,
            let riskReward = dict["riskReward"] as? Double,
            let dateString = dict["date"] as? String,
            let date = ISO8601DateFormatter().date(from: dateString)
        else {
            return nil
        }
        
        return Trade(
            id: id,
            symbol: symbol,
            type: type,
            direction: direction,
            entryPrice: entryPrice,
            exitPrice: dict["exitPrice"] as? Double,
            size: size,
            leverage: leverage,
            stopLoss: dict["stopLoss"] as? Double,
            takeProfits: dict["takeProfits"] as? [Double] ?? [],
            pnl: pnl,
            riskReward: riskReward,
            date: date,
            notes: dict["notes"] as? String ?? ""
        )
    }
}

enum TradeType: String, Codable, CaseIterable {
    case futures = "Futures"
    case spot = "Spot"
}

enum TradeDirection: String, Codable, CaseIterable {
    case long = "Long"
    case short = "Short"
}

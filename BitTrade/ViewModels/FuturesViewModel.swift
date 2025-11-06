//
//  FuturesViewModel.swift
//  BitTrade
//

import Foundation
import SwiftUI
import Combine

@MainActor
final class FuturesViewModel: ObservableObject {
    
    @Published var symbol: String = "BTC/USDT"
    @Published var direction: TradeDirection = .long
    @Published var entryPrice: String = "" {
        didSet { autoCalculate() }
    }
    @Published var stopLoss: String = "" {
        didSet { autoCalculate() }
    }
    @Published var takeProfits: [TakeProfitInput] = [
        TakeProfitInput(price: "", percentage: 33.33),
        TakeProfitInput(price: "", percentage: 33.33),
        TakeProfitInput(price: "", percentage: 33.34)
    ]
    
    private var leverage: Double { 10 }
    private var riskPercentage: Double {
        DataManager.shared.settings.defaultRisk
    }
    
    var accountBalance: Double = 10000
    
    @Published var dcaEntries: [String] = []
    
    @Published var calculatedPosition: FuturesPosition?
    @Published var liquidationPrice: Double = 0
    @Published var positionValue: Double = 0
    @Published var margin: Double = 0
    @Published var riskAmount: Double = 0
    @Published var potentialProfit: Double = 0
    @Published var riskRewardRatio: Double = 0
    @Published var totalPositionSize: Double = 0
    
    @Published var showSuccessAlert: Bool = false
    @Published var errorMessage: String?
    
    private var cancellables = Set<AnyCancellable>()
    private var autoCalcTask: Task<Void, Never>?
    
    init() {
        updateBalance()
    }
    
    func updateBalance() {
        accountBalance = DataManager.shared.getCurrentBalance()
        print("💰 FuturesVM: Current balance: \(accountBalance)")
    }
    
    // MARK: - Auto Calculate (z debounce)
    
    private func autoCalculate() {
        // Anuluj poprzednie zadanie
        autoCalcTask?.cancel()
        
        // Uruchom nowe z opóźnieniem 0.5s
        autoCalcTask = Task {
            try? await Task.sleep(nanoseconds: 500_000_000) // 0.5s
            
            guard !Task.isCancelled else { return }
            
            await MainActor.run {
                calculatePosition()
            }
        }
    }
    
    func calculatePosition() {
        updateBalance()
        
        guard
            let entry = Double(entryPrice.replacingOccurrences(of: ",", with: ".")),
            let sl = Double(stopLoss.replacingOccurrences(of: ",", with: ".")),
            entry > 0, sl > 0
        else {
            // Wyczyść jeśli dane niepełne
            if !entryPrice.isEmpty || !stopLoss.isEmpty {
                calculatedPosition = nil
                resetCalculations()
            }
            errorMessage = nil
            return
        }
        
        if direction == .long && sl >= entry {
            errorMessage = "Stop Loss musi być poniżej Entry dla pozycji Long"
            calculatedPosition = nil
            return
        }
        
        if direction == .short && sl <= entry {
            errorMessage = "Stop Loss musi być powyżej Entry dla pozycji Short"
            calculatedPosition = nil
            return
        }
        
        let avgEntry = calculateAverageEntry(baseEntry: entry)
        let riskUSD = accountBalance * (riskPercentage / 100)
        let slDistance = abs(avgEntry - sl)
        
        guard slDistance > 0 else {
            errorMessage = "Stop loss musi być różny od ceny wejścia"
            return
        }
        
        let totalSize = riskUSD / slDistance
        totalPositionSize = totalSize
        
        positionValue = avgEntry * totalSize
        margin = positionValue / leverage
        liquidationPrice = calculateLiquidationPrice(entry: avgEntry, leverage: leverage, direction: direction)
        riskAmount = slDistance * totalSize
        
        var tpLevels: [TakeProfitLevel] = []
        for tp in takeProfits {
            if let price = Double(tp.price.replacingOccurrences(of: ",", with: ".")), price > 0 {
                tpLevels.append(TakeProfitLevel(price: price, percentage: tp.percentage))
            }
        }
        
        if !tpLevels.isEmpty {
            potentialProfit = 0
            for tp in tpLevels {
                let tpDistance = abs(tp.price - avgEntry)
                let tpProfit = tpDistance * totalSize * (tp.percentage / 100)
                potentialProfit += tpProfit
            }
        } else {
            potentialProfit = 0
        }
        
        riskRewardRatio = riskAmount > 0 ? potentialProfit / riskAmount : 0
        
        calculatedPosition = FuturesPosition(
            symbol: symbol,
            direction: direction,
            entryPrice: avgEntry,
            size: totalSize,
            leverage: Int(leverage),
            stopLoss: sl,
            takeProfits: tpLevels,
            riskAmount: riskAmount,
            potentialProfit: potentialProfit,
            riskReward: riskRewardRatio,
            liquidationPrice: liquidationPrice
        )
        
        errorMessage = nil
    }
    
    private func calculateAverageEntry(baseEntry: Double) -> Double {
        var allEntries: [Double] = [baseEntry]
        
        for dcaStr in dcaEntries {
            if let dcaPrice = Double(dcaStr.replacingOccurrences(of: ",", with: ".")), dcaPrice > 0 {
                allEntries.append(dcaPrice)
            }
        }
        
        let percentagePerEntry = 100.0 / Double(allEntries.count)
        var totalValue: Double = 0
        
        for entry in allEntries {
            totalValue += entry * percentagePerEntry
        }
        
        return totalValue / 100.0
    }
    
    var dcaInfo: [(price: Double, percentage: Double, size: Double)] {
        guard let entry = Double(entryPrice.replacingOccurrences(of: ",", with: ".")), entry > 0 else {
            return []
        }
        
        var allEntries: [Double] = [entry]
        
        for dcaStr in dcaEntries {
            if let dcaPrice = Double(dcaStr.replacingOccurrences(of: ",", with: ".")), dcaPrice > 0 {
                allEntries.append(dcaPrice)
            }
        }
        
        let percentagePerEntry = 100.0 / Double(allEntries.count)
        let totalSize = totalPositionSize > 0 ? totalPositionSize : 0
        
        return allEntries.map {
            let sizeForEntry = totalSize * (percentagePerEntry / 100)
            return ($0, percentagePerEntry, sizeForEntry)
        }
    }
    
    private func calculateLiquidationPrice(entry: Double, leverage: Double, direction: TradeDirection) -> Double {
        let maintenanceMargin = 0.005
        
        if direction == .long {
            return entry * (1 - (1 / leverage) + maintenanceMargin)
        } else {
            return entry * (1 + (1 / leverage) - maintenanceMargin)
        }
    }
    
    func savePosition(with result: PositionCloseResult) {
        guard let position = calculatedPosition else {
            print("❌ No calculated position!")
            return
        }
        
        let noteText: String
        switch result.closeType {
        case .breakEven:
            noteText = "Zamknięte na BE (Break Even)"
        case .stopLoss:
            noteText = "Hit Stop Loss"
        case .takeProfit:
            noteText = "TP\(result.tpCount) osiągnięty (\(Int(result.percentage))%)"
        }
        
        print("💾 Creating trade:")
        print("   Symbol: \(position.symbol)")
        print("   P&L: \(result.pnl)")
        print("   Entry: \(position.entryPrice)")
        print("   Exit: \(result.exitPrice)")
        
        let trade = Trade(
            symbol: position.symbol,
            type: .futures,
            direction: position.direction,
            entryPrice: position.entryPrice,
            exitPrice: result.exitPrice,
            size: position.size,
            leverage: position.leverage,
            stopLoss: position.stopLoss,
            takeProfits: position.takeProfits.map { $0.price },
            pnl: result.pnl,
            riskReward: position.riskReward,
            date: Date(),
            notes: noteText
        )
        
        print("📤 Calling DataManager.saveTrade...")
        DataManager.shared.saveTrade(trade)
        
        print("⏳ Waiting for UI update...")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.updateBalance()
            print("✅ Balance updated to: \(self.accountBalance)")
        }
        
        showSuccessAlert = true
        
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            self.resetForm()
        }
    }
    
    func addDCAEntry() {
        dcaEntries.append("")
        calculatePosition()
    }
    
    func removeDCAEntry(at index: Int) {
        guard index < dcaEntries.count else { return }
        dcaEntries.remove(at: index)
        calculatePosition()
    }
    
    func addTakeProfit() {
        takeProfits.append(TakeProfitInput(price: "", percentage: 100 / Double(takeProfits.count + 1)))
        normalizeTPPercentages()
        calculatePosition()
    }
    
    func removeTakeProfit(at index: Int) {
        guard takeProfits.count > 1, index < takeProfits.count else { return }
        takeProfits.remove(at: index)
        normalizeTPPercentages()
        calculatePosition()
    }
    
    private func normalizeTPPercentages() {
        let count = Double(takeProfits.count)
        let basePercentage = 100.0 / count
        
        for i in 0..<takeProfits.count {
            if i == takeProfits.count - 1 {
                let sum = takeProfits.dropLast().reduce(0) { $0 + $1.percentage }
                takeProfits[i].percentage = 100 - sum
            } else {
                takeProfits[i].percentage = Double(Int(basePercentage * 100)) / 100
            }
        }
    }
    
    func resetForm() {
        entryPrice = ""
        stopLoss = ""
        takeProfits = [
            TakeProfitInput(price: "", percentage: 33.33),
            TakeProfitInput(price: "", percentage: 33.33),
            TakeProfitInput(price: "", percentage: 33.34)
        ]
        dcaEntries = []
        calculatedPosition = nil
        resetCalculations()
        errorMessage = nil
        
        updateBalance()
    }
    
    private func resetCalculations() {
        liquidationPrice = 0
        positionValue = 0
        margin = 0
        riskAmount = 0
        potentialProfit = 0
        riskRewardRatio = 0
        totalPositionSize = 0
    }
}

struct TakeProfitInput: Identifiable {
    let id = UUID()
    var price: String
    var percentage: Double
}

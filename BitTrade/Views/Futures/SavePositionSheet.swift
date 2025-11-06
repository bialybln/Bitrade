//
//  SavePositionSheet.swift
//  BitTrade
//

import SwiftUI

struct SavePositionSheet: View {
    
    let position: FuturesPosition
    let onSave: (PositionCloseResult) -> Void
    
    @Environment(\.dismiss) private var dismiss
    @State private var selectedCloseType: CloseType = .takeProfit
    @State private var selectedTPCount: Int = 0
    @State private var calculatedPnL: Double = 0
    @State private var closedPercentage: Double = 100
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    
                    positionSummaryCard
                    closeTypeSection
                    
                    if selectedCloseType == .takeProfit {
                        takeProfitSelectionSection
                    }
                    
                    pnlPreviewCard
                    
                    AnimatedButton(title: "Zapisz transakcję", style: .primary) {
                        savePosition()
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Zamknięcie pozycji")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Anuluj") { dismiss() }
                }
            }
            .onChange(of: selectedCloseType) { _, _ in calculatePnL() }
            .onChange(of: selectedTPCount) { _, _ in calculatePnL() }
            .onAppear {
                if !position.takeProfits.isEmpty {
                    selectedTPCount = 1
                }
                calculatePnL()
            }
        }
    }
    
    private var positionSummaryCard: some View {
        VStack(spacing: 12) {
            HStack {
                Text(position.symbol)
                    .font(.title2)
                    .fontWeight(.bold)
                
                Spacer()
                
                Text(position.direction.rawValue)
                    .font(.headline)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(position.direction == .long ? Color.green.opacity(0.2) : Color.red.opacity(0.2))
                    )
                    .foregroundStyle(position.direction == .long ? .green : .red)
            }
            
            Divider()
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Entry")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(position.entryPrice.formatted(.currency(code: "USD")))
                        .font(.subheadline)
                        .fontWeight(.semibold)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Wielkość")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(position.size.formatted(.number.precision(.fractionLength(4))))
                        .font(.subheadline)
                        .fontWeight(.semibold)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Ryzyko")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(position.riskAmount.formatted(.currency(code: "USD")))
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.orange)
                }
            }
        }
        .padding()
        .background(CardBackground())
    }
    
    private var closeTypeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Jak została zamknięta pozycja?")
                .font(.headline)
            
            VStack(spacing: 8) {
                closeTypeButton(type: .breakEven, title: "Break Even (BE)", icon: "equal.circle.fill")
                closeTypeButton(type: .stopLoss, title: "Stop Loss (SL)", icon: "xmark.circle.fill")
                closeTypeButton(type: .takeProfit, title: "Take Profit (TP)", icon: "checkmark.circle.fill")
            }
        }
        .padding()
        .background(CardBackground())
    }
    
    private func closeTypeButton(type: CloseType, title: String, icon: String) -> some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                selectedCloseType = type
                if type == .takeProfit && selectedTPCount == 0 && !position.takeProfits.isEmpty {
                    selectedTPCount = 1
                }
            }
        }) {
            HStack {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(
                        type == .breakEven ? .orange :
                        type == .stopLoss ? .red :
                        .green
                    )
                
                Text(title)
                    .font(.headline)
                
                Spacer()
                
                if selectedCloseType == type {
                    Image(systemName: "checkmark")
                        .foregroundStyle(Color.accentColor)
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(selectedCloseType == type ? Color.accentColor.opacity(0.1) : Color(.systemGray6))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(selectedCloseType == type ? Color.accentColor : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }
    
    private var takeProfitSelectionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Ile Take Profit zostało osiągniętych?")
                .font(.headline)
            
            VStack(spacing: 8) {
                ForEach(0..<position.takeProfits.count, id: \.self) { index in
                    tpSelectionButton(index: index)
                }
            }
        }
        .padding()
        .background(CardBackground())
    }
    
    private func tpSelectionButton(index: Int) -> some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                selectedTPCount = index + 1
            }
        }) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("TP\(index + 1)")
                        .font(.headline)
                    Text(position.takeProfits[index].price.formatted(.currency(code: "USD")))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
                
                let cumulativePercentage = position.takeProfits.prefix(index + 1).reduce(0) { $0 + $1.percentage }
                
                Text("\(Int(cumulativePercentage))%")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                
                if selectedTPCount == index + 1 {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(selectedTPCount == index + 1 ? Color.green.opacity(0.1) : Color(.systemGray6))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(selectedTPCount == index + 1 ? Color.green : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }
    
    private var pnlPreviewCard: some View {
        VStack(spacing: 16) {
            Text("Przewidywany wynik")
                .font(.headline)
                .foregroundStyle(.secondary)
            
            Text(calculatedPnL.formatted(.currency(code: "USD")))
                .font(.system(size: 48, weight: .bold))
                .foregroundStyle(calculatedPnL >= 0 ? .green : .red)
            
            HStack {
                Image(systemName: calculatedPnL >= 0 ? "arrow.up.right" : "arrow.down.right")
                Text(calculatedPnL >= 0 ? "Zysk" : "Strata")
            }
            .font(.subheadline)
            .foregroundStyle(calculatedPnL >= 0 ? .green : .red)
            
            // Debug info
            if calculatedPnL != 0 {
                VStack(spacing: 4) {
                    Text("Szczegóły:")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Text("Size: \(position.size.formatted(.number.precision(.fractionLength(4))))")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(
                    LinearGradient(
                        colors: calculatedPnL >= 0 ?
                            [Color.green.opacity(0.2), Color.green.opacity(0.05)] :
                            [Color.red.opacity(0.2), Color.red.opacity(0.05)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
    }
    
    // MARK: - Calculate P&L (BEZ LEVERAGE!)
    
    private func calculatePnL() {
        let entry = position.entryPrice
        let size = position.size
        let direction = position.direction
        
        var exitPrice: Double = 0
        var percentage: Double = 100
        
        switch selectedCloseType {
        case .breakEven:
            exitPrice = entry
            percentage = 100
            
        case .stopLoss:
            exitPrice = position.stopLoss
            percentage = 100
            
        case .takeProfit:
            guard selectedTPCount > 0, selectedTPCount <= position.takeProfits.count else {
                calculatedPnL = 0
                closedPercentage = 0
                return
            }
            
            var totalPercentage: Double = 0
            var weightedExit: Double = 0
            
            for i in 0..<selectedTPCount {
                let tp = position.takeProfits[i]
                weightedExit += tp.price * (tp.percentage / 100)
                totalPercentage += tp.percentage
            }
            
            exitPrice = weightedExit / (totalPercentage / 100)
            percentage = totalPercentage
        }
        
        closedPercentage = percentage
        
        // ✅ POPRAWKA: BEZ MNOŻENIA PRZEZ LEVERAGE
        // Size już jest obliczony z uwzględnieniem leverage w kalkulatorze
        let priceDiff = direction == .long ? (exitPrice - entry) : (entry - exitPrice)
        calculatedPnL = priceDiff * size * (percentage / 100)
        
        print("💵 P&L calculation:")
        print("   Entry: \(entry)")
        print("   Exit: \(exitPrice)")
        print("   Price diff: \(priceDiff)")
        print("   Size: \(size)")
        print("   Percentage: \(percentage)%")
        print("   P&L: \(calculatedPnL)")
    }
    
    private func savePosition() {
        let result = PositionCloseResult(
            closeType: selectedCloseType,
            tpCount: selectedTPCount,
            pnl: calculatedPnL,
            exitPrice: getExitPrice(),
            percentage: closedPercentage
        )
        
        onSave(result)
    }
    
    private func getExitPrice() -> Double {
        switch selectedCloseType {
        case .breakEven:
            return position.entryPrice
        case .stopLoss:
            return position.stopLoss
        case .takeProfit:
            guard selectedTPCount > 0, selectedTPCount <= position.takeProfits.count else {
                return position.entryPrice
            }
            
            var totalPercentage: Double = 0
            var weightedExit: Double = 0
            
            for i in 0..<selectedTPCount {
                let tp = position.takeProfits[i]
                weightedExit += tp.price * (tp.percentage / 100)
                totalPercentage += tp.percentage
            }
            
            return weightedExit / (totalPercentage / 100)
        }
    }
}

enum CloseType {
    case breakEven
    case stopLoss
    case takeProfit
}

struct PositionCloseResult {
    let closeType: CloseType
    let tpCount: Int
    let pnl: Double
    let exitPrice: Double
    let percentage: Double
}

#Preview {
    SavePositionSheet(
        position: FuturesPosition(
            symbol: "BTC/USDT",
            direction: .long,
            entryPrice: 44000,
            size: 0.5,
            leverage: 10,
            stopLoss: 43000,
            takeProfits: [
                TakeProfitLevel(price: 45000, percentage: 33.33),
                TakeProfitLevel(price: 46000, percentage: 33.33),
                TakeProfitLevel(price: 47000, percentage: 33.34)
            ],
            riskAmount: 500,
            potentialProfit: 1500,
            riskReward: 3.0,
            liquidationPrice: 40000
        ),
        onSave: { _ in }
    )
}

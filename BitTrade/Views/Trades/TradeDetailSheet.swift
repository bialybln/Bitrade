//
//  TradeDetailSheet.swift
//  BitTrade
//

import SwiftUI

struct TradeDetailSheet: View {
    
    let trade: Trade
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    
                    // Header
                    headerSection
                    
                    // P&L Card
                    pnlCard
                    
                    // Details
                    detailsSection
                    
                    // Notes
                    if !trade.notes.isEmpty {
                        notesSection
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Szczegóły transakcji")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Zamknij") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private var headerSection: some View {
        VStack(spacing: 12) {
            Text(trade.symbol)
                .font(.largeTitle)
                .fontWeight(.bold)
            
            HStack(spacing: 12) {
                Label(trade.type.rawValue, systemImage: trade.type == .futures ? "chart.line.uptrend.xyaxis" : "dollarsign.circle")
                    .font(.subheadline)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(Color.accentColor.opacity(0.2)))
                
                Label(trade.direction.rawValue, systemImage: trade.direction == .long ? "arrow.up.right" : "arrow.down.right")
                    .font(.subheadline)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(trade.direction == .long ? Color.green.opacity(0.2) : Color.red.opacity(0.2)))
                    .foregroundStyle(trade.direction == .long ? .green : .red)
            }
        }
    }
    
    private var pnlCard: some View {
        VStack(spacing: 16) {
            Text("Wynik")
                .font(.headline)
                .foregroundStyle(.secondary)
            
            Text(trade.pnl.formatted(.currency(code: "USD")))
                .font(.system(size: 44, weight: .bold))
                .foregroundStyle(trade.pnl >= 0 ? .green : .red)
            
            if trade.riskReward > 0 {
                Text("Risk:Reward 1:\(trade.riskReward.formatted(.number.precision(.fractionLength(2))))")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(
                    LinearGradient(
                        colors: [
                            trade.pnl >= 0 ? Color.green.opacity(0.1) : Color.red.opacity(0.1),
                            trade.pnl >= 0 ? Color.green.opacity(0.05) : Color.red.opacity(0.05)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
    }
    
    private var detailsSection: some View {
        VStack(spacing: 16) {
            detailRow(label: "Cena wejścia", value: trade.entryPrice.formatted(.currency(code: "USD")))
            
            if let exitPrice = trade.exitPrice {
                detailRow(label: "Cena wyjścia", value: exitPrice.formatted(.currency(code: "USD")))
            }
            
            detailRow(label: "Wielkość", value: trade.size.formatted())
            detailRow(label: "Dźwignia", value: "\(trade.leverage)x")
            
            if let sl = trade.stopLoss {
                detailRow(label: "Stop Loss", value: sl.formatted(.currency(code: "USD")))
            }
            
            if !trade.takeProfits.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Take Profits")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    
                    ForEach(Array(trade.takeProfits.enumerated()), id: \.offset) { index, tp in
                        HStack {
                            Text("TP \(index + 1)")
                                .font(.subheadline)
                            Spacer()
                            Text(tp.formatted(.currency(code: "USD")))
                                .font(.subheadline)
                                .fontWeight(.semibold)
                        }
                    }
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.systemGray6))
                )
            }
            
            detailRow(label: "Data", value: trade.date.formatted(date: .long, time: .shortened))
        }
        .padding()
        .background(CardBackground())
    }
    
    private func detailRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.semibold)
        }
    }
    
    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Notatki")
                .font(.headline)
            
            Text(trade.notes)
                .font(.body)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(CardBackground())
    }
}

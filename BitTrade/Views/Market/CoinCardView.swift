//
//  CoinCardView.swift
//  BitTrade
//

import SwiftUI
import Charts

struct CoinCardView: View {
    
    let coin: Coin
    @ObservedObject var viewModel: MarketViewModel
    
    var body: some View {
        HStack(spacing: 16) {
            
            // Icon
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color.accentColor, Color.accentColor.opacity(0.7)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 44, height: 44)
                .overlay(
                    Text(coin.symbol.prefix(1))
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                )
            
            // Info
            VStack(alignment: .leading, spacing: 4) {
                Text(coin.symbol)
                    .font(.headline)
                    .fontWeight(.bold)
                
                Text(coin.name)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            // Mini Chart
            if !coin.sparklineData.isEmpty {
                Chart {
                    ForEach(Array(coin.sparklineData.enumerated()), id: \.offset) { index, value in
                        LineMark(
                            x: .value("Index", index),
                            y: .value("Price", value)
                        )
                        .interpolationMethod(.catmullRom)
                        .foregroundStyle(coin.isPositiveChange ? Color.green : Color.red)
                    }
                }
                .chartXAxis(.hidden)
                .chartYAxis(.hidden)
                .frame(width: 60, height: 30)
            }
            
            // Price
            VStack(alignment: .trailing, spacing: 4) {
                Text(coin.price.formatted(.currency(code: "USD")))
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                Text("\(coin.change24h >= 0 ? "+" : "")\(coin.change24h.formatted(.number.precision(.fractionLength(2))))%")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(coin.isPositiveChange ? .green : .red)
            }
        }
        .padding()
        .background(CardBackground())
    }
}

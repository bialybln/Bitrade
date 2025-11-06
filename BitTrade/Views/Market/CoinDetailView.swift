//
//  CoinDetailView.swift
//  BitTrade
//

import SwiftUI
import Charts

struct CoinDetailView: View {
    
    let coin: Coin
    @ObservedObject var viewModel: MarketViewModel
    @State private var selectedInterval: ChartInterval = .day1
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                
                // Header
                headerSection
                
                // Price Card
                priceCard
                
                // Interval Selector
                intervalSelector
                
                // Chart
                chartSection
                
                // Stats
                statsSection
            }
            .padding()
        }
        .background(
            AnimatedGradientBackground(
                colors: coin.isPositiveChange
                    ? [Color.green.opacity(0.1), Color.green.opacity(0.05), Color(.systemBackground)]
                    : [Color.red.opacity(0.1), Color.red.opacity(0.05), Color(.systemBackground)]
            )
        )
        .navigationTitle(coin.symbol)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(action: {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        viewModel.toggleFavorite(coin)
                    }
                }) {
                    Image(systemName: viewModel.isFavorite(coin) ? "star.fill" : "star")
                        .foregroundStyle(viewModel.isFavorite(coin) ? .yellow : .secondary)
                }
            }
        }
    }
    
    private var headerSection: some View {
        HStack(spacing: 16) {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color.accentColor, Color.accentColor.opacity(0.7)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 60, height: 60)
                .overlay(
                    Text(coin.symbol.prefix(1))
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(coin.name)
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text(coin.symbol)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
        }
    }
    
    private var priceCard: some View {
        VStack(spacing: 16) {
            Text(coin.price.formatted(.currency(code: "USD")))
                .font(.system(size: 44, weight: .bold))
            
            HStack(spacing: 8) {
                Image(systemName: coin.isPositiveChange ? "arrow.up.right" : "arrow.down.right")
                Text("\(coin.change24h >= 0 ? "+" : "")\(coin.change24h.formatted(.number.precision(.fractionLength(2))))%")
                    .fontWeight(.semibold)
                Text("24h")
                    .foregroundStyle(.secondary)
            }
            .font(.headline)
            .foregroundStyle(coin.isPositiveChange ? .green : .red)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .background(CardBackground())
    }
    
    private var intervalSelector: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(ChartInterval.allCases, id: \.self) { interval in
                    Button(action: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            selectedInterval = interval
                        }
                    }) {
                        Text(interval.rawValue)
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundStyle(selectedInterval == interval ? .white : .primary)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(
                                Capsule()
                                    .fill(selectedInterval == interval ? Color.accentColor : Color(.systemGray5))
                            )
                    }
                }
            }
        }
    }
    
    private var chartSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Wykres")
                .font(.headline)
            
            if !coin.sparklineData.isEmpty {
                Chart {
                    ForEach(Array(coin.sparklineData.enumerated()), id: \.offset) { index, value in
                        LineMark(
                            x: .value("Time", index),
                            y: .value("Price", value)
                        )
                        .interpolationMethod(.catmullRom)
                        .foregroundStyle(
                            LinearGradient(
                                colors: coin.isPositiveChange
                                    ? [Color.green, Color.green.opacity(0.5)]
                                    : [Color.red, Color.red.opacity(0.5)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        
                        AreaMark(
                            x: .value("Time", index),
                            y: .value("Price", value)
                        )
                        .interpolationMethod(.catmullRom)
                        .foregroundStyle(
                            LinearGradient(
                                colors: coin.isPositiveChange
                                    ? [Color.green.opacity(0.3), Color.green.opacity(0.05)]
                                    : [Color.red.opacity(0.3), Color.red.opacity(0.05)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                    }
                }
                .frame(height: 250)
                .chartXAxis(.hidden)
            }
        }
        .padding()
        .background(CardBackground())
    }
    
    private var statsSection: some View {
        VStack(spacing: 16) {
            Text("Statystyki")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            statRow(label: "Kapitalizacja", value: coin.marketCap.formatted(.currency(code: "USD")))
            statRow(label: "Wolumen 24h", value: coin.volume.formatted(.currency(code: "USD")))
            statRow(label: "Max 24h", value: coin.high24h.formatted(.currency(code: "USD")))
            statRow(label: "Min 24h", value: coin.low24h.formatted(.currency(code: "USD")))
        }
        .padding()
        .background(CardBackground())
    }
    
    private func statRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.semibold)
        }
    }
}

//
//  StatisticsView.swift
//  BitTrade
//

import SwiftUI

struct StatisticsView: View {
    
    @StateObject private var viewModel = StatisticsViewModel()
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    
                    // Period Selector
                    periodSelector
                    
                    // Win Rate Card
                    winRateCard
                    
                    // Key Metrics
                    keyMetrics
                    
                    // Additional Stats
                    additionalStats
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Statystyki")
            .navigationBarTitleDisplayMode(.large)
            .onChange(of: viewModel.selectedPeriod) { _, _ in
                viewModel.calculateStats()
            }
            .onAppear {
                viewModel.calculateStats()
            }
            .refreshable {
                viewModel.calculateStats()
            }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("TradeAdded"))) { _ in
                print("📢 StatisticsView received TradeAdded notification")
                viewModel.calculateStats()
            }
        }
    }
    
    private var periodSelector: some View {
        Picker("Okres", selection: $viewModel.selectedPeriod) {
            ForEach(StatisticsPeriod.allCases, id: \.self) { period in
                Text(period.rawValue).tag(period)
            }
        }
        .pickerStyle(.segmented)
    }
    
    private var winRateCard: some View {
        VStack(spacing: 16) {
            Text("Win Rate")
                .font(.headline)
                .foregroundStyle(.secondary)
            
            ZStack {
                Circle()
                    .stroke(Color(.systemGray5), lineWidth: 20)
                
                Circle()
                    .trim(from: 0, to: viewModel.winRate / 100)
                    .stroke(
                        LinearGradient(
                            colors: [Color.green, Color.accentColor],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        style: StrokeStyle(lineWidth: 20, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                
                VStack(spacing: 4) {
                    Text("\(Int(viewModel.winRate))%")
                        .font(.system(size: 44, weight: .bold))
                    Text("\(viewModel.totalTrades) transakcji")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: 200, height: 200)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .background(CardBackground())
    }
    
    private var keyMetrics: some View {
        VStack(spacing: 16) {
            metricCard(
                title: "Całkowity P&L",
                value: viewModel.totalPnL.formatted(.currency(code: "USD")),
                color: viewModel.totalPnL >= 0 ? .green : .red,
                icon: "dollarsign.circle.fill"
            )
            
            HStack(spacing: 16) {
                metricCard(
                    title: "Średnie R:R",
                    value: "1:\(viewModel.avgRR.formatted(.number.precision(.fractionLength(2))))",
                    color: Color.accentColor,
                    icon: "chart.line.uptrend.xyaxis"
                )
                
                metricCard(
                    title: "Expectancy",
                    value: viewModel.expectancy.formatted(.currency(code: "USD")),
                    color: viewModel.expectancy >= 0 ? .green : .red,
                    icon: "function"
                )
            }
        }
    }
    
    private func metricCard(title: String, value: String, color: Color, icon: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
            
            Text(title)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundStyle(color)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(color.opacity(0.1))
        )
    }
    
    private var additionalStats: some View {
        VStack(spacing: 12) {
            Text("Dodatkowe statystyki")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            statRow(label: "Max Drawdown", value: "\(viewModel.maxDrawdown.formatted(.number.precision(.fractionLength(2))))%")
            statRow(label: "Liczba transakcji", value: "\(viewModel.totalTrades)")
            
            let wins = Int(Double(viewModel.totalTrades) * (viewModel.winRate / 100))
            let losses = viewModel.totalTrades - wins
            
            statRow(label: "Wygrane", value: "\(wins)", color: .green)
            statRow(label: "Przegrane", value: "\(losses)", color: .red)
        }
        .padding()
        .background(CardBackground())
    }
    
    private func statRow(label: String, value: String, color: Color = .primary) -> some View {
        HStack {
            Text(label)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.semibold)
                .foregroundStyle(color)
        }
    }
}

#Preview {
    StatisticsView()
}

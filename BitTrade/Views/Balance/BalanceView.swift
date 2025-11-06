//
//  BalanceView.swift
//  BitTrade
//

import SwiftUI
import Charts

struct BalanceView: View {
    
    @StateObject private var viewModel = BalanceViewModel()
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    
                    Text(viewModel.currentBalance.formatted(.currency(code: "USD")))
                        .font(.system(size: 48, weight: .bold))
                    
                    HStack(spacing: 20) {
                        VStack(spacing: 4) {
                            Text("P&L")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text(viewModel.totalPnL.formatted(.currency(code: "USD")))
                                .font(.headline)
                                .foregroundStyle(viewModel.totalPnL >= 0 ? .green : .red)
                        }
                        
                        Divider()
                            .frame(height: 30)
                        
                        VStack(spacing: 4) {
                            Text("Zmiana")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            
                            let initialBalance = DataManager.shared.settings.initialBalance
                            let changePercent = initialBalance > 0 ? ((viewModel.currentBalance - initialBalance) / initialBalance) * 100 : 0
                            
                            Text("\(changePercent >= 0 ? "+" : "")\(String(format: "%.1f", changePercent))%")
                                .font(.headline)
                                .foregroundStyle(changePercent >= 0 ? .green : .red)
                        }
                    }
                    
                    Picker("Okres", selection: $viewModel.selectedPeriod) {
                        ForEach(StatisticsPeriod.allCases, id: \.self) { period in
                            Text(period.rawValue).tag(period)
                        }
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: viewModel.selectedPeriod) { _, _ in
                        viewModel.calculateBalance()
                    }
                    
                    if !viewModel.balanceHistory.isEmpty {
                        Chart {
                            ForEach(viewModel.balanceHistory, id: \.0) { item in
                                LineMark(
                                    x: .value("Data", item.0),
                                    y: .value("Bilans", item.1)
                                )
                                .interpolationMethod(.catmullRom)
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [Color.accentColor, Color.accentColor.opacity(0.5)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                
                                AreaMark(
                                    x: .value("Data", item.0),
                                    y: .value("Bilans", item.1)
                                )
                                .interpolationMethod(.catmullRom)
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [Color.accentColor.opacity(0.3), Color.accentColor.opacity(0.05)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                            }
                        }
                        .frame(height: 250)
                        .chartYAxis {
                            AxisMarks(position: .leading)
                        }
                    } else {
                        Text("Brak danych do wyświetlenia")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .frame(height: 250)
                    }
                }
                .padding()
            }
            .navigationTitle("Bilans")
            .onAppear {
                viewModel.calculateBalance()
            }
            .refreshable {
                viewModel.refresh()
            }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("TradeAdded"))) { _ in
                viewModel.refresh()
            }
        }
    }
}

#Preview {
    BalanceView()
}

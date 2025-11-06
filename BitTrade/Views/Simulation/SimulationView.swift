//
//  SimulationView.swift
//  BitTrade
//

import SwiftUI
import Charts

struct SimulationView: View {
    
    @StateObject private var viewModel = SimulationViewModel()
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    
                    // Info Card
                    infoCard
                    
                    // Parameters
                    parametersSection
                    
                    // Run Button
                    runButton
                    
                    // Results
                    if let result = viewModel.result {
                        resultsSection(result: result)
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Symulator")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    private var infoCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "waveform.path.ecg")
                    .font(.title2)
                    .foregroundStyle(Color.accentColor)
                
                Text("Co jeśli...")
                    .font(.headline)
                    .fontWeight(.bold)
            }
            
            Text("Symuluj wyniki tradingu z różnymi parametrami. Zobacz jak zmiana win rate, R:R lub ryzyka wpłynie na Twój portfel.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(CardBackground())
    }
    
    private var parametersSection: some View {
        VStack(spacing: 20) {
            
            // Starting Balance
            VStack(alignment: .leading, spacing: 8) {
                Text("Kapitał początkowy")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                
                HStack {
                    Text("$")
                        .foregroundStyle(.secondary)
                    TextField("10000", value: $viewModel.parameters.startingBalance, format: .number)
                        .keyboardType(.decimalPad)
                        .textFieldStyle(.roundedBorder)
                }
            }
            
            // Risk Per Trade
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Ryzyko na transakcję")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("\(viewModel.parameters.riskPerTrade.formatted(.number.precision(.fractionLength(1))))%")
                        .font(.headline)
                        .foregroundStyle(.orange)
                }
                
                Slider(value: $viewModel.parameters.riskPerTrade, in: 0.1...5, step: 0.1)
                    .tint(.orange)
            }
            
            // Win Rate
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Win Rate")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("\(Int(viewModel.parameters.winRate))%")
                        .font(.headline)
                        .foregroundStyle(.green)
                }
                
                Slider(value: $viewModel.parameters.winRate, in: 0...100, step: 1)
                    .tint(.green)
            }
            
            // Average R:R
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Średnie Risk:Reward")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("1:\(viewModel.parameters.avgRR.formatted(.number.precision(.fractionLength(1))))")
                        .font(.headline)
                    .foregroundStyle(Color.accentColor)                }
                
                Slider(value: $viewModel.parameters.avgRR, in: 0.5...5, step: 0.1)
                    .tint(.accentColor)
            }
            
            // Number of Trades
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Liczba transakcji")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("\(viewModel.parameters.numberOfTrades)")
                        .font(.headline)
                }
                
                Slider(value: Binding(
                    get: { Double(viewModel.parameters.numberOfTrades) },
                    set: { viewModel.parameters.numberOfTrades = Int($0) }
                ), in: 10...500, step: 10)
                    .tint(.accentColor)
            }
        }
        .padding()
        .background(CardBackground())
    }
    
    private var runButton: some View {
        AnimatedButton(
            title: viewModel.isRunning ? "Symulacja w toku..." : "Uruchom symulację",
            style: .primary
        ) {
            viewModel.runSimulation()
        }
        .disabled(viewModel.isRunning)
    }
    
    private func resultsSection(result: SimulationResult) -> some View {
        VStack(spacing: 20) {
            
            // Summary Card
            VStack(spacing: 16) {
                Text(result.scenario)
                    .font(.headline)
                    .foregroundStyle(.secondary)
                
                VStack(spacing: 8) {
                    Text("Bilans końcowy")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    
                    Text(result.finalBalance.formatted(.currency(code: "USD")))
                        .font(.system(size: 40, weight: .bold))
                }
                
                Divider()
                
                HStack(spacing: 40) {
                    VStack(spacing: 4) {
                        Text("P&L")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(result.totalPnL.formatted(.currency(code: "USD")))
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundStyle(result.totalPnL >= 0 ? .green : .red)
                    }
                    
                    VStack(spacing: 4) {
                        Text("ROI")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        
                        let roi = (result.totalPnL / result.initialBalance) * 100
                        Text("\(roi >= 0 ? "+" : "")\(roi.formatted(.number.precision(.fractionLength(1))))%")
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundStyle(roi >= 0 ? .green : .red)
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 24)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(
                        LinearGradient(
                            colors: [Color.accentColor.opacity(0.1), Color.accentColor.opacity(0.05)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            
            // Detailed Stats
            VStack(spacing: 16) {
                Text("Szczegóły symulacji")
                    .font(.headline)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                statRow(label: "Kapitał początkowy", value: result.initialBalance.formatted(.currency(code: "USD")))
                statRow(label: "Kapitał końcowy", value: result.finalBalance.formatted(.currency(code: "USD")))
                statRow(label: "Liczba transakcji", value: "\(result.totalTrades)")
                statRow(label: "Win Rate", value: "\(Int(result.winRate))%")
                statRow(label: "Średnie R:R", value: "1:\(result.avgRR.formatted(.number.precision(.fractionLength(2))))")
                statRow(label: "Max Drawdown", value: "\(result.maxDrawdown.formatted(.number.precision(.fractionLength(2))))%")
            }
            .padding()
            .background(CardBackground())
        }
        .transition(.scale.combined(with: .opacity))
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

#Preview {
    SimulationView()
}

//
//  CalculatorView.swift
//  BitTrade
//

import SwiftUI

struct CalculatorView: View {
    
    @StateObject private var viewModel = CalculatorViewModel()
    @State private var selectedTool: CalculatorTool = .targetPrice
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                
                // Tool Selector
                toolSelector
                
                // Content
                ScrollView {
                    VStack(spacing: 20) {
                        switch selectedTool {
                        case .targetPrice:
                            targetPriceCalculator
                        case .feeCalculator:
                            feeCalculator
                        case .positionSize:
                            positionSizeCalculator
                        }
                    }
                    .padding()
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Narzędzia")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    private var toolSelector: some View {
        Picker("Narzędzie", selection: $selectedTool) {
            ForEach(CalculatorTool.allCases, id: \.self) { tool in
                Text(tool.rawValue).tag(tool)
            }
        }
        .pickerStyle(.segmented)
        .padding()
        .background(Color(.systemBackground))
    }
    
    // MARK: - Target Price Calculator
    
    private var targetPriceCalculator: some View {
        VStack(spacing: 20) {
            
            VStack(alignment: .leading, spacing: 12) {
                Text("Kalkulator ceny docelowej")
                    .font(.headline)
                
                Text("Oblicz cenę Take Profit na podstawie wymaganego Risk:Reward")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(CardBackground())
            
            VStack(spacing: 16) {
                CustomTextField(
                    title: "Cena wejścia",
                    text: $viewModel.entryPrice,
                    placeholder: "0.00",
                    keyboardType: .decimalPad
                )
                
                CustomTextField(
                    title: "Stop Loss",
                    text: $viewModel.stopLoss,
                    placeholder: "0.00",
                    keyboardType: .decimalPad
                )
                
                CustomTextField(
                    title: "Wymagane R:R",
                    text: $viewModel.targetRR,
                    placeholder: "2.0",
                    keyboardType: .decimalPad
                )
            }
            .padding()
            .background(CardBackground())
            
            AnimatedButton(title: "Oblicz", style: .primary) {
                viewModel.calculateTargetPrice()
            }
            
            if viewModel.calculatedTP > 0 {
                VStack(spacing: 12) {
                    Text("Take Profit")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                    
                    Text(viewModel.calculatedTP.formatted(.currency(code: "USD")))
                        .font(.system(size: 40, weight: .bold))
                        .foregroundStyle(.green)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 24)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.green.opacity(0.1))
                )
                .transition(.scale.combined(with: .opacity))
            }
        }
    }
    
    // MARK: - Fee Calculator
    
    private var feeCalculator: some View {
        VStack(spacing: 20) {
            
            VStack(alignment: .leading, spacing: 12) {
                Text("Kalkulator prowizji")
                    .font(.headline)
                
                Text("Oblicz koszt prowizji giełdowej")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(CardBackground())
            
            VStack(spacing: 16) {
                CustomTextField(
                    title: "Wartość transakcji",
                    text: .constant(""),
                    placeholder: "0.00",
                    keyboardType: .decimalPad
                )
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Prowizja")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    
                    HStack {
                        Text("0.1%")
                            .font(.headline)
                        Spacer()
                    }
                    
                    Slider(value: .constant(0.1), in: 0...1, step: 0.01)
                        .tint(.orange)
                }
            }
            .padding()
            .background(CardBackground())
            
            VStack(spacing: 12) {
                Text("Koszt prowizji")
                    .font(.headline)
                    .foregroundStyle(.secondary)
                
                Text("$0.00")
                    .font(.system(size: 40, weight: .bold))
                    .foregroundStyle(.orange)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 24)
            .background(CardBackground())
        }
    }
    
    // MARK: - Position Size Calculator
    
    private var positionSizeCalculator: some View {
        VStack(spacing: 20) {
            
            VStack(alignment: .leading, spacing: 12) {
                Text("Kalkulator wielkości pozycji")
                    .font(.headline)
                
                Text("Oblicz optymalną wielkość pozycji na podstawie ryzyka")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(CardBackground())
            
            VStack(spacing: 16) {
                CustomTextField(
                    title: "Kapitał",
                    text: .constant("10000"),
                    placeholder: "0.00",
                    keyboardType: .decimalPad
                )
                
                CustomTextField(
                    title: "Ryzyko (%)",
                    text: .constant("1"),
                    placeholder: "1.0",
                    keyboardType: .decimalPad
                )
                
                CustomTextField(
                    title: "Dystans do SL ($)",
                    text: .constant(""),
                    placeholder: "0.00",
                    keyboardType: .decimalPad
                )
            }
            .padding()
            .background(CardBackground())
            
            VStack(spacing: 12) {
                Text("Wielkość pozycji")
                    .font(.headline)
                    .foregroundStyle(.secondary)
                
                Text("0.0 BTC")
                    .font(.system(size: 40, weight: .bold))
                    .foregroundStyle(Color.accentColor)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 24)
            .background(CardBackground())
        }
    }
}

enum CalculatorTool: String, CaseIterable {
    case targetPrice = "Cena TP"
    case feeCalculator = "Prowizja"
    case positionSize = "Wielkość"
}

#Preview {
    CalculatorView()
}

//
//  FuturesView.swift
//  BitTrade
//

import SwiftUI

struct FuturesView: View {
    
    @StateObject private var viewModel = FuturesViewModel()
    @FocusState private var focusedField: FuturesField?
    @State private var showingSaveSheet = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    
                    // Header Info Card
                    accountInfoCard
                    
                    // Main Inputs (BEZ PRZYCISKU)
                    mainInputsSection
                    
                    // DCA Section
                    if !viewModel.dcaEntries.isEmpty || viewModel.dcaInfo.count > 1 {
                        dcaSection
                    } else {
                        addDCAButton
                    }
                    
                    // Take Profits
                    takeProfitsSection
                    
                    // Calculated Results
                    if viewModel.calculatedPosition != nil {
                        resultsCard
                    }
                    
                    // Error message
                    if let error = viewModel.errorMessage {
                        errorCard(error)
                    }
                    
                    // Action Buttons
                    actionButtons
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Kalkulator Futures")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Gotowe") {
                        focusedField = nil
                    }
                    .fontWeight(.semibold)
                }
            }
            .onTapGesture {
                focusedField = nil
            }
            .sheet(isPresented: $showingSaveSheet) {
                if let position = viewModel.calculatedPosition {
                    SavePositionSheet(
                        position: position,
                        onSave: { result in
                            viewModel.savePosition(with: result)
                            showingSaveSheet = false
                        }
                    )
                }
            }
            .alert("Pozycja zapisana!", isPresented: $viewModel.showSuccessAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("Kapitał zaktualizowany: \(viewModel.accountBalance.formatted(.currency(code: "USD")))")
            }
            .onAppear {
                viewModel.updateBalance()
            }
        }
    }
    
    // MARK: - Account Info Card
    
    private var accountInfoCard: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Kapitał")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(viewModel.accountBalance.formatted(.currency(code: "USD")))
                        .font(.title2)
                        .fontWeight(.bold)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Ryzyko (z ustawień)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("\(Int(DataManager.shared.settings.defaultRisk))%")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundStyle(.orange)
                }
            }
        }
        .padding()
        .background(CardBackground())
    }
    
    // MARK: - Main Inputs (BEZ PRZYCISKU - AUTO CALCULATE)
    
    private var mainInputsSection: some View {
        VStack(spacing: 16) {
            // Symbol & Direction
            HStack(spacing: 12) {
                TextField("Symbol", text: $viewModel.symbol)
                    .textFieldStyle(.roundedBorder)
                    .focused($focusedField, equals: .symbol)
                
                Picker("", selection: $viewModel.direction) {
                    Text("Long").tag(TradeDirection.long)
                    Text("Short").tag(TradeDirection.short)
                }
                .pickerStyle(.segmented)
                .frame(width: 140)
            }
            
            // Entry Price
            HStack {
                Text("Cena wejścia")
                    .frame(width: 120, alignment: .leading)
                TextField("0.00", text: $viewModel.entryPrice)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .textFieldStyle(.roundedBorder)
                    .focused($focusedField, equals: .entry)
            }
            
            // Stop Loss
            HStack {
                Text("Stop Loss")
                    .frame(width: 120, alignment: .leading)
                TextField("0.00", text: $viewModel.stopLoss)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .textFieldStyle(.roundedBorder)
                    .focused($focusedField, equals: .stopLoss)
            }
            
            // Position Size (automatycznie)
            if let position = viewModel.calculatedPosition {
                VStack(spacing: 8) {
                    HStack {
                        Text("Wielkość pozycji")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text("\(position.size.formatted(.number.precision(.fractionLength(4))))")
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundStyle(Color.accentColor)
                    }
                    
                    // Mini info
                    HStack(spacing: 20) {
                        VStack(spacing: 4) {
                            Text("Wartość")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                            Text(viewModel.positionValue.formatted(.currency(code: "USD")))
                                .font(.caption)
                                .fontWeight(.semibold)
                        }
                        
                        VStack(spacing: 4) {
                            Text("Marża")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                            Text(viewModel.margin.formatted(.currency(code: "USD")))
                                .font(.caption)
                                .fontWeight(.semibold)
                        }
                        
                        VStack(spacing: 4) {
                            Text("Likwidacja")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                            Text(viewModel.liquidationPrice.formatted(.currency(code: "USD")))
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundStyle(.red)
                        }
                    }
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.accentColor.opacity(0.1))
                )
                .transition(.scale.combined(with: .opacity))
            }
        }
        .padding()
        .background(CardBackground())
    }
    
    // MARK: - Add DCA Button
    
    private var addDCAButton: some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                viewModel.addDCAEntry()
            }
        }) {
            HStack {
                Image(systemName: "plus.circle.fill")
                    .font(.title3)
                Text("Dodaj DCA (Uśrednianie)")
                    .font(.headline)
            }
            .foregroundStyle(Color.accentColor)
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.accentColor.opacity(0.1))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.accentColor.opacity(0.3), style: StrokeStyle(lineWidth: 1, dash: [5]))
                    )
            )
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - DCA Section
    
    private var dcaSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("DCA (Uśrednianie pozycji)")
                    .font(.headline)
                
                Spacer()
                
                Button(action: {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        viewModel.addDCAEntry()
                    }
                }) {
                    Label("Dodaj", systemImage: "plus.circle.fill")
                        .font(.subheadline)
                        .foregroundStyle(Color.accentColor)
                }
            }
            
            if !viewModel.dcaEntries.isEmpty {
                dcaBreakdownCard
            }
            
            if !viewModel.dcaEntries.isEmpty {
                VStack(spacing: 12) {
                    ForEach(Array(viewModel.dcaEntries.enumerated()), id: \.offset) { index, price in
                        HStack(spacing: 12) {
                            Text("DCA \(index + 1)")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .frame(width: 70, alignment: .leading)
                            
                            TextField("Cena", text: $viewModel.dcaEntries[index])
                                .keyboardType(.decimalPad)
                                .textFieldStyle(.roundedBorder)
                                .focused($focusedField, equals: .dca(index))
                            
                            Button(action: {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    viewModel.removeDCAEntry(at: index)
                                }
                            }) {
                                Image(systemName: "minus.circle.fill")
                                    .font(.title3)
                                    .foregroundStyle(.red)
                            }
                        }
                    }
                }
            }
        }
        .padding()
        .background(CardBackground())
    }
    
    // MARK: - DCA Breakdown Card
    
    private var dcaBreakdownCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Podział pozycji")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)
            
            let dcaInfo = viewModel.dcaInfo
            
            ForEach(Array(dcaInfo.enumerated()), id: \.offset) { index, info in
                HStack {
                    if index == 0 {
                        Text("Entry")
                            .font(.subheadline)
                            .foregroundStyle(Color.accentColor)
                    } else {
                        Text("DCA \(index)")
                            .font(.subheadline)
                            .foregroundStyle(.orange)
                    }
                    
                    Spacer()
                    
                    if info.price > 0 {
                        Text(info.price.formatted(.currency(code: "USD")))
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }
                    
                    Text("•")
                        .foregroundStyle(.secondary)
                    
                    if info.size > 0 {
                        Text("\(info.size.formatted(.number.precision(.fractionLength(4))))")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundStyle(.green)
                    } else {
                        Text("\(Int(info.percentage))%")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 4)
            }
            
            Divider()
            
            if let avgEntry = viewModel.calculatedPosition?.entryPrice {
                HStack {
                    Text("Średnia Entry")
                        .font(.subheadline)
                        .fontWeight(.bold)
                    
                    Spacer()
                    
                    Text(avgEntry.formatted(.currency(code: "USD")))
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundStyle(Color.accentColor)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.accentColor.opacity(0.05))
        )
    }
    
    // MARK: - Take Profits Section
    
    private var takeProfitsSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Take Profit")
                    .font(.headline)
                Spacer()
                Button(action: { viewModel.addTakeProfit() }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                        .foregroundStyle(.green)
                }
            }
            
            ForEach(Array(viewModel.takeProfits.enumerated()), id: \.element.id) { index, tp in
                HStack(spacing: 12) {
                    Text("TP \(index + 1)")
                        .frame(width: 50)
                    
                    TextField("Cena", text: $viewModel.takeProfits[index].price)
                        .keyboardType(.decimalPad)
                        .textFieldStyle(.roundedBorder)
                        .focused($focusedField, equals: .takeProfit(index))
                        .onChange(of: viewModel.takeProfits[index].price) { _, _ in
                            viewModel.calculatePosition()
                        }
                    
                    Text("\(Int(tp.percentage))%")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .frame(width: 50)
                    
                    if viewModel.takeProfits.count > 1 {
                        Button(action: { viewModel.removeTakeProfit(at: index) }) {
                            Image(systemName: "minus.circle.fill")
                                .foregroundStyle(.red)
                        }
                    }
                }
            }
        }
        .padding()
        .background(CardBackground())
    }
    
    // MARK: - Results Card
    
    private var resultsCard: some View {
        VStack(spacing: 20) {
            Text("Analiza pozycji")
                .font(.headline)
            
            Divider()
            
            resultRow(title: "Wartość pozycji", value: viewModel.positionValue.formatted(.currency(code: "USD")))
            resultRow(title: "Wymagana marża", value: viewModel.margin.formatted(.currency(code: "USD")))
            resultRow(title: "Cena likwidacji", value: viewModel.liquidationPrice.formatted(.currency(code: "USD")), color: .red)
            
            Divider()
            
            resultRow(title: "Ryzyko ($)", value: viewModel.riskAmount.formatted(.currency(code: "USD")), color: .orange)
            resultRow(title: "Potencjalny zysk", value: viewModel.potentialProfit.formatted(.currency(code: "USD")), color: .green)
            
            // R:R Ratio
            VStack(spacing: 8) {
                Text("Risk:Reward")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("1")
                        .font(.title2)
                    Text(":")
                        .font(.title)
                        .fontWeight(.bold)
                    Text(String(format: "%.2f", viewModel.riskRewardRatio))
                        .font(.system(size: 44, weight: .bold))
                        .foregroundStyle(viewModel.riskRewardRatio >= 2 ? .green : viewModel.riskRewardRatio >= 1.5 ? .orange : .red)
                }
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(viewModel.riskRewardRatio >= 2 ? Color.green.opacity(0.1) : Color.orange.opacity(0.1))
            )
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.accentColor.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .strokeBorder(Color.accentColor.opacity(0.3), lineWidth: 1)
                )
        )
    }
    
    private func resultRow(title: String, value: String, color: Color = .primary) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.semibold)
                .foregroundStyle(color)
        }
    }
    
    // MARK: - Error Card
    
    private func errorCard(_ message: String) -> some View {
        HStack {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)
            Text(message)
                .font(.subheadline)
            Spacer()
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.orange.opacity(0.1))
        )
    }
    
    // MARK: - Action Buttons
    
    private var actionButtons: some View {
        VStack(spacing: 12) {
            AnimatedButton(
                title: "Zapisz do historii",
                style: .primary
            ) {
                focusedField = nil
                showingSaveSheet = true
            }
            .disabled(viewModel.calculatedPosition == nil)
            
            AnimatedButton(title: "Resetuj formularz", style: .secondary) {
                viewModel.resetForm()
                focusedField = nil
            }
        }
    }
}

// MARK: - Focus Field Enum

enum FuturesField: Hashable {
    case symbol
    case entry
    case stopLoss
    case takeProfit(Int)
    case dca(Int)
}

#Preview {
    FuturesView()
}

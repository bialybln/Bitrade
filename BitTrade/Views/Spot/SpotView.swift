//
//  SpotView.swift
//  BitTrade
//

import SwiftUI

struct SpotView: View {
    
    @StateObject private var viewModel = SpotViewModel()
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    
                    // Symbol
                    symbolSection
                    
                    // Direction
                    directionSection
                    
                    // Price & Amount
                    inputSection
                    
                    // Fee
                    feeSection
                    
                    // Total
                    totalSection
                    
                    // Actions
                    actionsSection
                    
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Spot Trading")
            .navigationBarTitleDisplayMode(.large)
            .onChange(of: viewModel.price) { _, _ in viewModel.calculateTotal() }
            .onChange(of: viewModel.amount) { _, _ in viewModel.calculateTotal() }
            .alert("Transakcja zapisana!", isPresented: $viewModel.showSuccessAlert) {
                Button("OK", role: .cancel) { }
            }
        }
    }
    
    private var symbolSection: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Para")
                    .font(.headline)
                Spacer()
            }
            
            TextField("BTC/USDT", text: $viewModel.symbol)
                .textFieldStyle(.roundedBorder)
                .font(.body)
        }
        .padding()
        .background(CardBackground())
    }
    
    private var directionSection: some View {
        VStack(spacing: 12) {
            Picker("Typ transakcji", selection: $viewModel.direction) {
                Text("Kup").tag(TradeDirection.long)
                Text("Sprzedaj").tag(TradeDirection.short)
            }
            .pickerStyle(.segmented)
        }
        .padding()
        .background(CardBackground())
    }
    
    private var inputSection: some View {
        VStack(spacing: 16) {
            CustomTextField(
                title: "Cena",
                text: $viewModel.price,
                placeholder: "0.00",
                keyboardType: .decimalPad
            )
            
            CustomTextField(
                title: "Ilość",
                text: $viewModel.amount,
                placeholder: "0.00",
                keyboardType: .decimalPad
            )
        }
        .padding()
        .background(CardBackground())
    }
    
    private var feeSection: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Prowizja")
                    .font(.headline)
                Spacer()
                Text("\(viewModel.fee.formatted())%")
                    .font(.title3)
                    .fontWeight(.semibold)
            }
            
            Slider(value: $viewModel.fee, in: 0...1, step: 0.01)
                .tint(.orange)
                .onChange(of: viewModel.fee) { _, _ in viewModel.calculateTotal() }
        }
        .padding()
        .background(CardBackground())
    }
    
    private var totalSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Wartość")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                Text(viewModel.total.formatted(.currency(code: "USD")))
                    .font(.title3)
                    .fontWeight(.semibold)
            }
            
            HStack {
                Text("Razem z prowizją")
                    .font(.headline)
                Spacer()
                Text(viewModel.totalWithFee.formatted(.currency(code: "USD")))
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(Color.accentColor)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(
                    LinearGradient(
                        colors: [Color.accentColor.opacity(0.1), Color.accentColor.opacity(0.05)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
    }
    
    private var actionsSection: some View {
        VStack(spacing: 12) {
            AnimatedButton(title: "Zapisz transakcję", style: .primary) {
                viewModel.saveToHistory()
            }
            
            AnimatedButton(title: "Resetuj", style: .secondary) {
                viewModel.resetForm()
            }
        }
    }
}

#Preview {
    SpotView()
}

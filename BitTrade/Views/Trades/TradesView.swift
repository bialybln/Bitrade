//
//  TradesView.swift
//  BitTrade
//

import SwiftUI

struct TradesView: View {
    
    @StateObject private var viewModel = TradesViewModel()
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                filterSection
                
                if viewModel.filteredTrades.isEmpty {
                    emptyState
                } else {
                    tradesList
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Transakcje (\(viewModel.trades.count))")
            .navigationBarTitleDisplayMode(.large)
            .sheet(item: $viewModel.selectedTrade) { trade in
                TradeDetailSheet(trade: trade)
            }
            .onAppear {
                print("📱 TradesView appeared")
                viewModel.loadTrades()
            }
            .refreshable {
                viewModel.loadTrades()
            }
        }
    }
    
    private var filterSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(TradeFilter.allCases, id: \.self) { filter in
                    FilterButton(
                        filter: filter,
                        isSelected: viewModel.selectedFilter == filter,
                        action: {
                            withAnimation {
                                viewModel.selectedFilter = filter
                            }
                        }
                    )
                }
            }
            .padding()
        }
        .background(Color(.systemBackground))
    }
    
    private var tradesList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(viewModel.filteredTrades) { trade in
                    TradeCardView(trade: trade)
                        .onTapGesture {
                            viewModel.selectedTrade = trade
                        }
                        .contextMenu {
                            Button(role: .destructive) {
                                viewModel.deleteTrade(trade)
                            } label: {
                                Label("Usuń", systemImage: "trash")
                            }
                        }
                }
            }
            .padding()
        }
    }
    
    private var emptyState: some View {
        VStack(spacing: 20) {
            Image(systemName: "chart.line.uptrend.xyaxis")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)
            
            Text("Brak transakcji")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Twoje transakcje pojawią się tutaj")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

private struct FilterButton: View {
    let filter: TradeFilter
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(filter.rawValue)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(isSelected ? .white : .primary)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(isSelected ? Color.accentColor : Color(.systemGray5))
                )
        }
    }
}

private struct TradeCardView: View {
    let trade: Trade
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(trade.symbol)
                        .font(.headline)
                        .fontWeight(.bold)
                    
                    HStack(spacing: 6) {
                        Text(trade.type.rawValue)
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(Color.accentColor.opacity(0.2)))
                            .foregroundStyle(Color.accentColor)
                        
                        Text(trade.direction.rawValue)
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(trade.direction == .long ? Color.green.opacity(0.2) : Color.red.opacity(0.2)))
                            .foregroundStyle(trade.direction == .long ? .green : .red)
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(trade.pnl.formatted(.currency(code: "USD")))
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundStyle(trade.pnl >= 0 ? .green : .red)
                    
                    if trade.riskReward > 0 {
                        Text("R:R 1:\(trade.riskReward.formatted(.number.precision(.fractionLength(2))))")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            
            Divider()
            
            HStack {
                InfoItem(label: "Entry", value: trade.entryPrice.formatted(.currency(code: "USD")))
                Spacer()
                InfoItem(label: "Size", value: trade.size.formatted(.number.precision(.fractionLength(4))))
                Spacer()
                InfoItem(label: "Leverage", value: "\(trade.leverage)x")
            }
            
            HStack {
                Text(trade.date.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
            }
        }
        .padding()
        .background(CardBackground())
    }
}

private struct InfoItem: View {
    let label: String
    let value: String
    
    var body: some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.subheadline)
                .fontWeight(.semibold)
        }
    }
}

#Preview {
    TradesView()
}

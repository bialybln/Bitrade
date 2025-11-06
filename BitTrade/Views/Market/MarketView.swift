//
//  MarketView.swift
//  BitTrade
//

import SwiftUI

struct MarketView: View {
    
    @StateObject private var viewModel = MarketViewModel()
    @Namespace private var animation
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    
                    // Top Movers
                    if !viewModel.topMovers.isEmpty {
                        topMoversSection
                    }
                    
                    // Watchlist
                    if !viewModel.favoriteCoins.isEmpty {
                        watchlistSection
                    }
                    
                    // All Markets
                    allMarketsSection
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Rynek")
            .navigationBarTitleDisplayMode(.large)
            .refreshable {
                await viewModel.refresh()
            }
            .onAppear {
                if viewModel.coins.isEmpty {
                    Task {
                        await viewModel.loadMarkets()
                    }
                }
            }
        }
    }
    
    private var topMoversSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Top Movers")
                .font(.headline)
                .padding(.horizontal, 4)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(viewModel.topMovers) { coin in
                        TopMoverCard(coin: coin, namespace: animation)
                    }
                }
            }
        }
    }
    
    private var watchlistSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Obserwowane")
                .font(.headline)
                .padding(.horizontal, 4)
            
            ForEach(viewModel.favoriteCoins) { coin in
                NavigationLink(destination: CoinDetailView(coin: coin, viewModel: viewModel)) {
                    CoinCardView(coin: coin, viewModel: viewModel)
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    private var allMarketsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Wszystkie rynki")
                .font(.headline)
                .padding(.horizontal, 4)
            
            if viewModel.isLoading {
                ForEach(0..<3, id: \.self) { _ in
                    ShimmerCard(height: 80)
                }
            } else {
                ForEach(viewModel.coins) { coin in
                    NavigationLink(destination: CoinDetailView(coin: coin, viewModel: viewModel)) {
                        CoinCardView(coin: coin, viewModel: viewModel)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

// MARK: - Top Mover Card

struct TopMoverCard: View {
    
    let coin: Coin
    let namespace: Namespace.ID
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(coin.symbol)
                    .font(.headline)
                    .fontWeight(.bold)
                
                Spacer()
                
                Image(systemName: coin.isPositiveChange ? "arrow.up.right" : "arrow.down.right")
                    .font(.caption)
                    .foregroundStyle(coin.isPositiveChange ? .green : .red)
            }
            
            Text(coin.price.formatted(.currency(code: "USD")))
                .font(.title3)
                .fontWeight(.semibold)
            
            Text("\(coin.change24h >= 0 ? "+" : "")\(coin.change24h.formatted(.number.precision(.fractionLength(2))))%")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(coin.isPositiveChange ? .green : .red)
        }
        .frame(width: 140)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(
                    LinearGradient(
                        colors: [
                            coin.isPositiveChange ? Color.green.opacity(0.1) : Color.red.opacity(0.1),
                            coin.isPositiveChange ? Color.green.opacity(0.05) : Color.red.opacity(0.05)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
    }
}

#Preview {
    MarketView()
}

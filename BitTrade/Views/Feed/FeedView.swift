//
//  FeedView.swift
//  BitTrade
//

import SwiftUI

struct FeedView: View {
    
    @StateObject private var viewModel = FeedViewModel()
    
    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading && viewModel.articles.isEmpty {
                    loadingView
                } else if viewModel.articles.isEmpty {
                    emptyState
                } else {
                    articlesList
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Newsy Crypto")
            .navigationBarTitleDisplayMode(.large)
            .refreshable {
                await viewModel.refresh()
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: {
                        Task { await viewModel.loadNews() }
                    }) {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
        }
    }
    
    private var loadingView: some View {
        ScrollView {
            VStack(spacing: 16) {
                ForEach(0..<5, id: \.self) { _ in
                    ShimmerCard(height: 140)
                }
            }
            .padding()
        }
    }
    
    private var emptyState: some View {
        VStack(spacing: 20) {
            Image(systemName: "newspaper")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)
            
            Text("Brak newsów")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Odśwież, aby pobrać najnowsze wiadomości")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var articlesList: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(viewModel.articles) { article in
                    NewsCardView(article: article)
                }
            }
            .padding()
        }
    }
}

#Preview {
    FeedView()
}

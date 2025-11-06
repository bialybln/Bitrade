//
//  NewsCardView.swift
//  BitTrade
//

import SwiftUI

struct NewsCardView: View {
    
    let article: NewsArticle
    @State private var showingDetail = false
    
    var body: some View {
        Button(action: {
            showingDetail = true
        }) {
            VStack(alignment: .leading, spacing: 12) {
                
                // Image
                if let imageURL = article.imageURL {
                    AsyncImage(url: URL(string: imageURL)) { phase in
                        switch phase {
                        case .empty:
                            Rectangle()
                                .fill(Color(.systemGray5))
                                .frame(height: 180)
                                .overlay(
                                    ProgressView()
                                )
                        case .success(let image):
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(height: 180)
                                .clipped()
                        case .failure:
                            Rectangle()
                                .fill(Color(.systemGray5))
                                .frame(height: 180)
                                .overlay(
                                    Image(systemName: "photo")
                                        .foregroundStyle(.secondary)
                                )
                        @unknown default:
                            EmptyView()
                        }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                
                // Content
                VStack(alignment: .leading, spacing: 8) {
                    // Source & Date
                    HStack {
                        Text(article.source)
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundStyle(Color.accentColor)
                        Spacer()
                        
                        Text(article.publishedAt.formatted(.relative(presentation: .named)))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    
                    // Title
                    Text(article.title)
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundStyle(.primary)
                        .lineLimit(2)
                    
                    // Summary
                    Text(article.summary)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(3)
                }
                .padding(.horizontal, 4)
            }
            .padding()
            .background(CardBackground())
        }
        .buttonStyle(.plain)
        .sheet(isPresented: $showingDetail) {
            NewsDetailView(article: article)
        }
    }
}

// MARK: - News Detail View

struct NewsDetailView: View {
    
    let article: NewsArticle
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    
                    // Image
                    if let imageURL = article.imageURL {
                        AsyncImage(url: URL(string: imageURL)) { phase in
                            switch phase {
                            case .success(let image):
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(maxHeight: 300)
                                    .clipped()
                            default:
                                Rectangle()
                                    .fill(Color(.systemGray5))
                                    .frame(height: 300)
                            }
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 16) {
                        // Meta
                        HStack {
                            Label(article.source, systemImage: "newspaper")
                                .font(.subheadline)
                                .foregroundStyle(Color.accentColor)
                            Spacer()
                            
                            Text(article.publishedAt.formatted(date: .abbreviated, time: .shortened))
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        
                        // Title
                        Text(article.title)
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        // Summary
                        Text(article.summary)
                            .font(.body)
                            .foregroundStyle(.secondary)
                        
                        // Open in Browser Button
                        AnimatedButton(title: "Otwórz w przeglądarce", style: .primary) {
                            if let url = URL(string: article.url) {
                                openURL(url)
                            }
                        }
                    }
                    .padding()
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Zamknij") {
                        dismiss()
                    }
                }
            }
        }
    }
}

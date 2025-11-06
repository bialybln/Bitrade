//
//  FeedViewModel.swift
//  BitTrade
//

import Foundation
import SwiftUI
import Combine

@MainActor
final class FeedViewModel: ObservableObject {
    @Published var articles: [NewsArticle] = []
    @Published var isLoading = false
    
    init() {
        Task { await loadNews() }
    }
    
    func loadNews() async {
        isLoading = true
        await FeedService.shared.fetchNews()
        articles = FeedService.shared.articles
        isLoading = false
    }
    
    func refresh() async {
        await loadNews()
    }
}

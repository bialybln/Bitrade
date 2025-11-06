//
//  FeedService.swift
//  BitTrade
//

import Foundation
import SwiftUI
import Combine

final class FeedService: ObservableObject {
    
    static let shared = FeedService()
    
    @Published var articles: [NewsArticle] = []
    @Published var isLoading = false
    
    private var cancellables = Set<AnyCancellable>()
    
    private init() {}
    
    // MARK: - Fetch News
    
    func fetchNews() async {
        await MainActor.run {
            isLoading = true
        }
        
        try? await Task.sleep(nanoseconds: 1_500_000_000)
        
        let mockArticles = MockData.sampleNews
        
        await MainActor.run {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                self.articles = mockArticles
                self.isLoading = false
            }
        }
    }
    
    func refreshNews() async {
        await fetchNews()
    }
}

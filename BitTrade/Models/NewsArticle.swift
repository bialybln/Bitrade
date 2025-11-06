//
//  NewsArticle.swift
//  BitTrade
//

import Foundation

struct NewsArticle: Identifiable, Codable {
    let id: UUID
    let title: String
    let source: String
    let url: String
    let imageURL: String?
    let publishedAt: Date
    let summary: String
    
    init(
        id: UUID = UUID(),
        title: String,
        source: String,
        url: String,
        imageURL: String? = nil,
        publishedAt: Date,
        summary: String
    ) {
        self.id = id
        self.title = title
        self.source = source
        self.url = url
        self.imageURL = imageURL
        self.publishedAt = publishedAt
        self.summary = summary
    }
}

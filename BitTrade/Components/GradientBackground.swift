//
//  GradientBackground.swift
//  BitTrade
//

import SwiftUI

struct GradientBackground: View {
    
    let type: GradientType
    
    var body: some View {
        LinearGradient(
            colors: type.colors,
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
}

enum GradientType {
    case bullish
    case bearish
    case neutral
    case accent
    case card
    
    var colors: [Color] {
        switch self {
        case .bullish:
            return [
                Color(red: 0.2, green: 0.8, blue: 0.4).opacity(0.3),
                Color(red: 0.1, green: 0.6, blue: 0.3).opacity(0.1)
            ]
        case .bearish:
            return [
                Color(red: 0.9, green: 0.3, blue: 0.3).opacity(0.3),
                Color(red: 0.7, green: 0.1, blue: 0.2).opacity(0.1)
            ]
        case .neutral:
            return [
                Color(.systemGray6),
                Color(.systemGray5)
            ]
        case .accent:
            return [
                Color.accentColor.opacity(0.6),
                Color.accentColor.opacity(0.2)
            ]
        case .card:
            return [
                Color(.systemBackground),
                Color(.secondarySystemBackground)
            ]
        }
    }
}

struct AnimatedGradientBackground: View {
    
    @State private var animateGradient = false
    let colors: [Color]
    
    init(colors: [Color]) {
        self.colors = colors
    }
    
    var body: some View {
        LinearGradient(
            colors: colors,
            startPoint: animateGradient ? .topLeading : .bottomLeading,
            endPoint: animateGradient ? .bottomTrailing : .topTrailing
        )
        .ignoresSafeArea()
        .onAppear {
            withAnimation(
                .easeInOut(duration: 3)
                .repeatForever(autoreverses: true)
            ) {
                animateGradient.toggle()
            }
        }
    }
}

struct CardBackground: View {
    
    var cornerRadius: CGFloat = 16
    
    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius)
            .fill(
                LinearGradient(
                    colors: [
                        Color(.systemBackground),
                        Color(.secondarySystemBackground)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 5)
    }
}

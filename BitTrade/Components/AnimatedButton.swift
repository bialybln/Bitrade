//
//  AnimatedButton.swift
//  BitTrade
//

import SwiftUI

struct AnimatedButton: View {
    
    let title: String
    let style: ButtonStyleType
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: {
            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.impactOccurred()
            action()
        }) {
            Text(title)
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(style.foregroundColor)
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(style.backgroundColor)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .strokeBorder(style.borderColor, lineWidth: style.borderWidth)
                )
        }
        .scaleEffect(isPressed ? 0.96 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
    }
}

enum ButtonStyleType {
    case primary
    case secondary
    case danger
    case success
    case outline
    
    var backgroundColor: Color {
        switch self {
        case .primary:
            return Color.accentColor
        case .secondary:
            return Color(.systemGray5)
        case .danger:
            return Color.red
        case .success:
            return Color.green
        case .outline:
            return Color.clear
        }
    }
    
    var foregroundColor: Color {
        switch self {
        case .primary, .danger, .success:
            return .white
        case .secondary:
            return .primary
        case .outline:
            return .accentColor
        }
    }
    
    var borderColor: Color {
        switch self {
        case .outline:
            return Color.accentColor
        default:
            return Color.clear
        }
    }
    
    var borderWidth: CGFloat {
        switch self {
        case .outline:
            return 2
        default:
            return 0
        }
    }
}

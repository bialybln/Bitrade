//
//  CalculatorViewModel.swift
//  BitTrade
//

import Foundation
import SwiftUI
import Combine

@MainActor
final class CalculatorViewModel: ObservableObject {
    @Published var entryPrice: String = ""
    @Published var targetRR: String = "2"
    @Published var stopLoss: String = ""
    @Published var calculatedTP: Double = 0
    
    func calculateTargetPrice() {
        guard
            let entry = Double(entryPrice.replacingOccurrences(of: ",", with: ".")),
            let sl = Double(stopLoss.replacingOccurrences(of: ",", with: ".")),
            let rr = Double(targetRR.replacingOccurrences(of: ",", with: "."))
        else {
            calculatedTP = 0
            return
        }
        
        let risk = abs(entry - sl)
        let reward = risk * rr
        calculatedTP = entry + reward
    }
}

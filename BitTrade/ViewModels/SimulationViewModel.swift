//
//  SimulationViewModel.swift
//  BitTrade
//

import Foundation
import SwiftUI
import Combine

@MainActor
final class SimulationViewModel: ObservableObject {
    @Published var parameters = SimulationParameters()
    @Published var result: SimulationResult?
    @Published var isRunning = false
    
    func runSimulation() {
        isRunning = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            let finalBalance = self.parameters.startingBalance * (1 + (self.parameters.winRate / 100) * (self.parameters.avgRR - 1) * (self.parameters.riskPerTrade / 100) * Double(self.parameters.numberOfTrades))
            
            self.result = SimulationResult(
                scenario: "Symulacja \(self.parameters.numberOfTrades) transakcji",
                initialBalance: self.parameters.startingBalance,
                finalBalance: finalBalance,
                totalPnL: finalBalance - self.parameters.startingBalance,
                winRate: self.parameters.winRate,
                totalTrades: self.parameters.numberOfTrades,
                avgRR: self.parameters.avgRR,
                maxDrawdown: 15.5
            )
            
            self.isRunning = false
        }
    }
}

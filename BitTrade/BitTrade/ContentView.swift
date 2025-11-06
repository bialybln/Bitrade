//
//  ContentView.swift
//  BitTrade
//

import SwiftUI

struct ContentView: View {
    
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            FuturesView()
                .tabItem {
                    Label("Futures", systemImage: "chart.line.uptrend.xyaxis")
                }
                .tag(0)
            
            SpotView()
                .tabItem {
                    Label("Spot", systemImage: "dollarsign.circle")
                }
                .tag(1)
            
            TradesView()
                .tabItem {
                    Label("Transakcje", systemImage: "list.bullet.rectangle")
                }
                .tag(2)
            
            BalanceView()
                .tabItem {
                    Label("Bilans", systemImage: "chart.bar.fill")
                }
                .tag(3)
            
            StatisticsView()
                .tabItem {
                    Label("Statystyki", systemImage: "chart.pie.fill")
                }
                .tag(4)
            
            FeedView()
                .tabItem {
                    Label("Feed", systemImage: "newspaper.fill")
                }
                .tag(5)
            
            GoalsView()
                .tabItem {
                    Label("Cele", systemImage: "target")
                }
                .tag(6)
            
            MarketView()
                .tabItem {
                    Label("Rynek", systemImage: "bitcoinsign.circle.fill")
                }
                .tag(7)
            
            SimulationView()
                .tabItem {
                    Label("Symulacja", systemImage: "waveform.path.ecg")
                }
                .tag(8)
            
            CalculatorView()
                .tabItem {
                    Label("Kalkulator", systemImage: "function")
                }
                .tag(9)
            
            SettingsView()
                .tabItem {
                    Label("Ustawienia", systemImage: "gearshape.fill")
                }
                .tag(10)
        }
        .tint(.accentColor)
    }
}

#Preview {
    ContentView()
        .environmentObject(DataManager.shared)
}

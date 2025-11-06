//
//  BitTradeApp.swift
//  BitTrade
//

import SwiftUI
import SwiftData

@main
struct BitTradeApp: App {
    
    @StateObject private var dataManager = DataManager.shared
    
    init() {
        setupAppearance()
        print("🚀 BitTrade App started")
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(dataManager)
                .preferredColorScheme(dataManager.settings.theme == .dark ? .dark : dataManager.settings.theme == .light ? .light : nil)
                .onAppear {
                    if UserDefaults.standard.bool(forKey: "hasLaunchedBefore") == false {
                        print("🆕 First launch - seeding mock data")
                        dataManager.seedMockData()
                        UserDefaults.standard.set(true, forKey: "hasLaunchedBefore")
                    } else {
                        print("📊 Loading existing data...")
                        dataManager.loadData()
                    }
                }
        }
    }
    
    private func setupAppearance() {
        let tabBarAppearance = UITabBarAppearance()
        tabBarAppearance.configureWithOpaqueBackground()
        UITabBar.appearance().scrollEdgeAppearance = tabBarAppearance
        
        let navBarAppearance = UINavigationBarAppearance()
        navBarAppearance.configureWithOpaqueBackground()
        UINavigationBar.appearance().scrollEdgeAppearance = navBarAppearance
    }
}

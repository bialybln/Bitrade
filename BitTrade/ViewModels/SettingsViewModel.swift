//
//  SettingsViewModel.swift
//  BitTrade
//

import Foundation
import SwiftUI
import Combine

@MainActor
final class SettingsViewModel: ObservableObject {
    @Published var settings: UserSettings
    
    init() {
        settings = DataManager.shared.settings
    }
    
    func save() {
        DataManager.shared.saveSettings(settings)
    }
    
    func exportData() -> Data? {
        return DataManager.shared.exportToJSON()
    }
    
    func importData(_ data: Data) {
        do {
            try DataManager.shared.importFromJSON(data)
        } catch {
            print("Import failed: \(error)")
        }
    }
}

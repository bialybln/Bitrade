//
//  UserSettings.swift
//  BitTrade
//

import Foundation

struct UserSettings: Codable, Equatable {
    var initialBalance: Double
    var defaultRisk: Double
    var currency: String
    var theme: AppTheme
    var useFaceID: Bool
    var language: String
    var notificationsEnabled: Bool
    
    init(
        initialBalance: Double = 10000,
        defaultRisk: Double = 1.0,
        currency: String = "USD",
        theme: AppTheme = .system,
        useFaceID: Bool = false,
        language: String = "pl",
        notificationsEnabled: Bool = true
    ) {
        self.initialBalance = initialBalance
        self.defaultRisk = defaultRisk
        self.currency = currency
        self.theme = theme
        self.useFaceID = useFaceID
        self.language = language
        self.notificationsEnabled = notificationsEnabled
    }
    
    func toDictionary() -> [String: Any] {
        return [
            "initialBalance": initialBalance,
            "defaultRisk": defaultRisk,
            "currency": currency,
            "theme": theme.rawValue,
            "useFaceID": useFaceID,
            "language": language,
            "notificationsEnabled": notificationsEnabled
        ]
    }
    
    static func fromDictionary(_ dict: [String: Any]) -> UserSettings? {
        guard
            let initialBalance = dict["initialBalance"] as? Double,
            let defaultRisk = dict["defaultRisk"] as? Double,
            let currency = dict["currency"] as? String,
            let themeString = dict["theme"] as? String,
            let theme = AppTheme(rawValue: themeString),
            let useFaceID = dict["useFaceID"] as? Bool,
            let language = dict["language"] as? String,
            let notificationsEnabled = dict["notificationsEnabled"] as? Bool
        else {
            return nil
        }
        
        return UserSettings(
            initialBalance: initialBalance,
            defaultRisk: defaultRisk,
            currency: currency,
            theme: theme,
            useFaceID: useFaceID,
            language: language,
            notificationsEnabled: notificationsEnabled
        )
    }
}

enum AppTheme: String, Codable, CaseIterable {
    case light = "Jasny"
    case dark = "Ciemny"
    case system = "Systemowy"
}

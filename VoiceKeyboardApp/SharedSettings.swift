//
//  SharedSettings.swift
//  VoiceKeyboardApp
//
//  Created by Алам Мамедов on 17.10.25.
//

import Foundation

struct SharedSettings {
    static let appGroup = "group.com.alammamedov34.voicekeyboard" 
    private static var defaults: UserDefaults? {
        return UserDefaults(suiteName: appGroup)
    }

    private static let apiKeyKey = ""

    static func saveAPIKey(_ key: String) {
        defaults?.set(key, forKey: apiKeyKey)
        defaults?.synchronize()
    }

    static func getAPIKey() -> String? {
        return defaults?.string(forKey: apiKeyKey)
    }

    static func removeAPIKey() {
        defaults?.removeObject(forKey: apiKeyKey)
    }
}

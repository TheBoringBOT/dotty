//
//  FontPreference.swift
//  dotty
//
//  Created by Gareth Richards on 2025-10-19.
//

import SwiftUI

/// Font options available in the app
enum FontChoice: String, CaseIterable, Identifiable {
    case defaultFont = "default"
    case dyslexic = "dyslexic"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .defaultFont:
            return "Default"
        case .dyslexic:
            return "Dyslexic"
        }
    }

    var description: String {
        switch self {
        case .defaultFont:
            return "GeneralSans - Clean & minimal"
        case .dyslexic:
            return "OpenDyslexic - Easier to read"
        }
    }
}

/// Observable class managing font preferences
@Observable
class FontPreference {
    /// Shared singleton instance
    static let shared = FontPreference()

    /// Current font choice - triggers UI updates when changed
    var selectedFont: FontChoice {
        didSet {
            // Persist to UserDefaults whenever it changes
            UserDefaults.standard.set(selectedFont.rawValue, forKey: "selectedFont")
        }
    }

    private init() {
        // Load from UserDefaults on init
        if let stored = UserDefaults.standard.string(forKey: "selectedFont"),
           let choice = FontChoice(rawValue: stored) {
            self.selectedFont = choice
        } else {
            self.selectedFont = .defaultFont
        }
    }
}

//
//  AppAppearance.swift
//  fer
//
//  The theme chosen in Preferencias > Apariencia.
//  It is saved with @AppStorage("appearance"), so it stays after closing the app.
//

import SwiftUI

enum AppAppearance: String, CaseIterable, Identifiable {
    case system   // follow the iPhone setting
    case light
    case dark

    var id: String { rawValue }

    // Text shown in the Picker.
    var displayName: String {
        switch self {
        case .system: return "Sistema"
        case .light: return "Claro"
        case .dark: return "Oscuro"
        }
    }

    // What ferApp passes to .preferredColorScheme. nil = use the iPhone setting.
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

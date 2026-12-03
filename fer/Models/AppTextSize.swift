//
//  AppTextSize.swift
//  fer
//
//  The text size chosen in Preferencias > Accesibilidad.
//  It is saved with @AppStorage("textSize"), so it stays after closing the app.
//

import SwiftUI

enum AppTextSize: String, CaseIterable, Identifiable {
    case normal
    case large
    case extraLarge

    var id: String { rawValue }

    // Text shown in the Picker.
    var displayName: String {
        switch self {
        case .normal: return "Normal"
        case .large: return "Grande"
        case .extraLarge: return "Muy Grande"
        }
    }

    // The range of Dynamic Type sizes the app may use. ferApp passes it to .dynamicTypeSize.
    // Each option sets a minimum: the text is at least that big. If the iPhone already uses
    // a bigger text size (Settings > Accessibility), that bigger size still wins.
    var range: ClosedRange<DynamicTypeSize> {
        switch self {
        case .normal: return .xSmall ... .accessibility5      // follow the iPhone
        case .large: return .xxLarge ... .accessibility5      // at least two steps bigger
        case .extraLarge: return .xxxLarge ... .accessibility5 // at least three steps bigger
        }
    }
}

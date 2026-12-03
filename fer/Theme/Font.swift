//
//  Font.swift
//  fer
//
//  Created by MAC on 27/11/26.
//
//  OpenSans, the Fundación's font, is the font of the whole app.
//  The three files (Regular, SemiBold, Bold) are registered in Info.plist (UIAppFonts).
//

import Foundation
import SwiftUI
import UIKit

extension Font {
    static func openSansRegular(_ size: CGFloat) -> Font {
        .custom("OpenSans-Regular", size: size)
    }

    static func openSansSemiBold(_ size: CGFloat) -> Font {
        .custom("OpenSans-SemiBold", size: size)
    }

    static func openSansBold(_ size: CGFloat) -> Font {
        .custom("OpenSans-Bold", size: size)
    }

    // OpenSans version of the iOS text styles: use .font(.openSans(.headline))
    // instead of .font(.headline). It has the same size and grows with the text size
    // option, like the system style. weight nil = the style's usual weight
    // (headline is semibold, the rest regular).
    static func openSans(_ style: Font.TextStyle, weight: Font.Weight? = nil) -> Font {
        let usualWeight: Font.Weight = (style == .headline) ? .semibold : .regular
        return .custom(OpenSansName.forWeight(weight ?? usualWeight),
                       size: OpenSansName.baseSize(of: style),
                       relativeTo: style)
    }
}

// Helpers to pick the right OpenSans file. OpenSans only has three weights in the app,
// so every SwiftUI weight goes to the closest one.
enum OpenSansName {
    static func forWeight(_ weight: Font.Weight) -> String {
        switch weight {
        case .medium, .semibold: return "OpenSans-SemiBold"
        case .bold, .heavy, .black: return "OpenSans-Bold"
        default: return "OpenSans-Regular" // ultraLight, thin, light, regular
        }
    }

    // Size of each iOS text style at the default text size (Apple's table).
    static func baseSize(of style: Font.TextStyle) -> CGFloat {
        switch style {
        case .largeTitle: return 34
        case .title: return 28
        case .title2: return 22
        case .title3: return 20
        case .headline, .body: return 17
        case .callout: return 16
        case .subheadline: return 15
        case .footnote: return 13
        case .caption: return 12
        case .caption2: return 11
        default: return 17
        }
    }

    // The segmented Pickers (Anuncios, Preferencias) are UIKit controls: SwiftUI's .font
    // doesn't reach them. This gives them OpenSans too. ferApp calls it once at launch.
    static func applyToUIKitControls() {
        let regular = UIFontMetrics(forTextStyle: .subheadline)
            .scaledFont(for: UIFont(name: "OpenSans-Regular", size: 13) ?? .systemFont(ofSize: 13))
        let semibold = UIFontMetrics(forTextStyle: .subheadline)
            .scaledFont(for: UIFont(name: "OpenSans-SemiBold", size: 13) ?? .systemFont(ofSize: 13))
        let segmented = UISegmentedControl.appearance()
        segmented.setTitleTextAttributes([.font: regular], for: .normal)
        segmented.setTitleTextAttributes([.font: semibold], for: .selected)
    }
}

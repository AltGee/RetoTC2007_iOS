//
//  StatusBarBackground.swift
//  fer
//
//  Screens whose title scrolls with the content (Inicio) have no bar on top, so the cards
//  slid under the clock and the battery. This paints the status bar area with the
//  background color, so the content disappears under it instead.
//

import SwiftUI

extension View {
    // isOn: false leaves the status bar see-through (the detail with a picture uses it,
    // so the picture goes up behind the clock).
    func statusBarBackground(isOn: Bool = true) -> some View {
        // A 0-point bar at the top: .background ignores the safe area by default,
        // so its color grows up and covers the status bar area.
        safeAreaInset(edge: .top, spacing: 0) {
            Color.clear
                .frame(height: 0)
                .background(isOn ? Color.ferBackground : Color.clear)
        }
    }
}

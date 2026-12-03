//
//  ReadableWidth.swift
//  fer
//
//  Keeps the content of every screen in one centered column on big screens
//  (iPad, iPhone in landscape, the open iPhone Duo). On a normal iPhone in portrait
//  the screen is narrower than the limit, so nothing changes there.
//

import SwiftUI

enum Layout {
    // Widest the content column can get (it already includes the 20-point side margins).
    // 760 fits two cards side by side (see cardColumns) and keeps lines of text easy to read.
    static let maxContentWidth: CGFloat = 760

    // Columns for the announcement cards: as many as fit, each at least 340 points wide.
    // iPhone in portrait: 1 column. iPad or iPhone in landscape: 2 columns.
    static let cardColumns = [
        GridItem(.adaptive(minimum: 340), spacing: 20, alignment: .top)
    ]
}

extension View {
    // Use it after the side padding: .padding(.horizontal, 20).readableWidth()
    func readableWidth() -> some View {
        self
            .frame(maxWidth: Layout.maxContentWidth)   // no wider than the limit...
            .frame(maxWidth: .infinity)                // ...and centered in the screen.
    }
}

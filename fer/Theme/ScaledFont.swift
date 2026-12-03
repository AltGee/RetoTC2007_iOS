//
//  ScaledFont.swift
//  fer
//
//  .font(.system(size: 18)) always stays at 18 points: it ignores the text size option.
//  .scaledFont(size: 18) starts at 18 points and grows with "Grande" / "Muy Grande"
//  (and with the iPhone's own text size), like .headline or .body do.
//

import SwiftUI

struct ScaledFont: ViewModifier {

    // @ScaledMetric turns the base size into the size for the current text setting.
    @ScaledMetric private var size: CGFloat
    private let weight: Font.Weight

    init(size: CGFloat, weight: Font.Weight) {
        _size = ScaledMetric(wrappedValue: size, relativeTo: .body)
        self.weight = weight
    }

    func body(content: Content) -> some View {
        // OpenSans (the Fundación's font). fixedSize: @ScaledMetric already grew the size,
        // so the font must not grow it a second time.
        content.font(.custom(OpenSansName.forWeight(weight), fixedSize: size))
    }
}

extension View {
    // Use it like .font(.system(size:weight:)): .scaledFont(size: 18, weight: .semibold)
    func scaledFont(size: CGFloat, weight: Font.Weight = .regular) -> some View {
        modifier(ScaledFont(size: size, weight: weight))
    }
}

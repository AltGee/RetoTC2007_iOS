//
//  SectionLabel.swift
//  fer
//
//  Section label used on every screen (Inicio, Preferencias, Notificaciones):
//  a short line on top and the text in capitals, bold and spaced out.
//  It was born in Inicio; now every screen uses this one so they all look the same.
//

import SwiftUI

struct SectionLabel: View {

    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {

            Rectangle()
                .fill(Color.ferPrimary)
                .frame(width: 26, height: 2)

            Text(text.uppercased())
                .scaledFont(size: 14, weight: .bold)
                .tracking(2)
                .foregroundStyle(Color.ferPrimary)
        }
    }
}

#Preview {
    SectionLabel(text: "Lo más reciente")
        .padding()
}

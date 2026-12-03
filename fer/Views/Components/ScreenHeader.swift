//
//  ScreenHeader.swift
//  fer
//
//  Header shared by the three tabs (Inicio, Anuncios, Preferencias): big title + bell.
//  Every tab uses this one, so the title font, size, color and the bell are always identical.
//  The screen that uses it adds the side margin (20 points), same as its content.
//

import SwiftUI

struct ScreenHeader: View {

    let title: String

    var body: some View {
        HStack {
            Text(title)
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundStyle(Color.ferOnSurface)

            Spacer()

            NotificationBell()
        }
        .padding(.top, 8)
    }
}

#Preview {
    ScreenHeader(title: "Inicio")
        .padding(.horizontal, 20)
        .environment(AppModel(repository: PreviewRepository()))
}

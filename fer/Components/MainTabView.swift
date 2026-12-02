//
//  MainTabView.swift
//  fer
//
//  Created by Jesus Corona on 26/11/26.
//


import SwiftUI

struct MainTabView: View {
    @State private var seleccion: AppTab = .anuncios

    // Notifications shared by Inicio and Anuncios, so "read" stays in sync between both.
    @State private var notifications: [NotificationItem] = NotificationItem.samples

    var body: some View {
        VStack(spacing: 0) {
            Group {
                switch seleccion {
                case .anuncios:
                    AnnouncementsView(notifications: $notifications)

                case .inicio:
                    HomeView(notifications: $notifications)

                case .preferencias:
                    PreferenceView(
                        showDummtTopBar: true,
                        showDummyBottomBar: false,
                        notifications: $notifications
                    )
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            FerTabBar(seleccion: $seleccion)
        }
    }
}

#Preview {
    MainTabView()
}

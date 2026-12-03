//
//  NotificationBell.swift
//  fer
//
//  Bell button used in the headers of Inicio and Anuncios.
//  Tapping it opens NotificationsView inside the screen's NavigationStack.


import SwiftUI

struct NotificationBell: View {

    @Environment(AppModel.self) private var model

    var body: some View {
        NavigationLink {
            NotificationsView()
                .navigationTitle("Notificaciones")
                .navigationBarTitleDisplayMode(.inline)
        } label: {
            // "bell.badge" shows a small dot when there is something new.
            Image(systemName: model.notifications.hasUnread ? "bell.badge" : "bell")
                .font(.title2)
                .foregroundStyle(Color.ferOnSurface)
        }
        .accessibilityLabel(model.notifications.hasUnread ? "Notificaciones, hay nuevas" : "Notificaciones")
    }
}

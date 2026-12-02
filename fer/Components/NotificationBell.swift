//
//  NotificationBell.swift
//  fer
//
//  Bell button used in the headers of Inicio and Anuncios.
//  Tapping it opens NotificationsView inside the screen's NavigationStack.


import SwiftUI

struct NotificationBell: View {

    // The shared list of notifications (it lives in MainTabView).
    @Binding var notifications: [NotificationItem]

    // True when at least one notification has not been read yet.
    var hasUnread: Bool {
        notifications.contains { !$0.isRead }
    }

    var body: some View {
        NavigationLink {
            NotificationsView(items: $notifications)
                .navigationTitle("Notificaciones")
                .navigationBarTitleDisplayMode(.inline)
        } label: {
            // "bell.badge" shows a small dot when there is something new.
            Image(systemName: hasUnread ? "bell.badge" : "bell")
                .font(.title2)
                .foregroundStyle(Color.ferOnSurface)
        }
        .accessibilityLabel(hasUnread ? "Notificaciones, hay nuevas" : "Notificaciones")
    }
}

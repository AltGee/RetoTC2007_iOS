//
//  NotificationItem+Firestore.swift
//  fer
//
//  Turns a FerNotification (Firestore) into a NotificationItem (what the views use).
//

import Foundation

extension NotificationItem {

    init(from notification: FerNotification) {
        self.init(
            sectionTitle: NotificationItem.sectionTitle(for: notification.date),
            title: notification.title,
            message: notification.message,
            creationDate: notification.date,
            icon: NotificationItem.icon(for: notification.type)
        )
    }

    static func sectionTitle(for date: Date) -> String {
        if Calendar.current.isDateInToday(date) { return "Hoy" }
        let days = Calendar.current.dateComponents([.day], from: date, to: Date()).day ?? 0
        if days < 7 { return "Esta semana" }
        return "Anteriores"
    }

    static func icon(for type: PostType) -> String {
        switch type {
        case .general: return "megaphone.fill"
        case .scholarship: return "graduationcap.fill"
        case .applicants: return "doc.text.fill"
        }
    }
}
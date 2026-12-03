//
//  SampleNotifications.swift
//  fer
//
//  Fake notifications used while Firebase is not connected.
//  MainTabView starts with this list.
//

import Foundation

extension NotificationItem {

    static let samples: [NotificationItem] = [
        NotificationItem(
            sectionTitle: "Hoy",
            title: "Nuevo anuncio general",
            message: "Se publicó el taller de desarrollo profesional.",
            detailMessage: "Se publicó el taller de desarrollo profesional. Revisa la pantalla de Inicio para ver los detalles.",
            creationDate: .now.addingTimeInterval(-300),
            icon: "megaphone.fill",
            isRead: false
        ),
        NotificationItem(
            sectionTitle: "Hoy",
            title: "Renovación de becas 2026",
            message: "Ya se encuentran disponibles las renovaciones.",
            creationDate: .now.addingTimeInterval(-3600),
            icon: "graduationcap.fill",
            isRead: false
        ),
        NotificationItem(
            sectionTitle: "Esta semana",
            title: "Convocatoria 2026",
            message: "Ya se encuentra abierta la convocatoria para aspirantes.",
            creationDate: .now.addingTimeInterval(-86400 * 2),
            icon: "doc.text.fill",
            isRead: true
        )
    ]
}

//
//  NotificationItem.swift
//  fer
//
//  Created by MAC on 27/11/26.
//

import Foundation

struct NotificationItem: Identifiable, Hashable {
    var id: String = UUID().uuidString
    let sectionTitle: String
    let title: String
    let message: String
    var detailMessage: String? = nil
    let creationDate: Date
    var icon: String = "bell"
    var isRead: Bool = false
    // Firestore id of the post this notification talks about. nil = it has none,
    // so tapping it opens the detail sheet instead of the post.
    var publicationId: String? = nil
}

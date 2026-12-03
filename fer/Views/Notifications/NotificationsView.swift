//
//  NotificationsView.swift
//  fer
//
//  Created by MAC on 27/11/26.
//

import Foundation
import SwiftUI

struct NotificationsView: View {
    @Environment(AppModel.self) private var model
    @State private var selectedItem: NotificationItem?
    
    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 22) {
                // Loading / error (with "Reintentar") / empty message.
                FeedStatus(state: model.notifications.state, isEmpty: model.notifications.items.isEmpty) {
                    await model.notifications.load()
                } skeleton: {
                    VStack(spacing: 10) {
                        ForEach(0..<5, id: \.self) { _ in
                            SkeletonNotificationCard()
                        }
                    }
                }
                ForEach(model.notifications.sections, id: \.title) { section in
                    VStack(alignment: .leading, spacing: 10) {
                        // Same section label as the rest of the app.
                        SectionLabel(text: section.title)
                        ForEach(section.items) { item in
                            NotificationCardView(item: item) {
                                // markRead returns the updated copy (isRead == true) for the sheet.
                                selectedItem = model.notifications.markRead(item.id) ?? item
                            }
                        }
                    }
                }
            }
            // 20 points from the edge, same as every other screen.
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            // Centered column on big screens (iPad, landscape).
            .readableWidth()
        }
        .background(Color.ferBackground)
        .sheet(item: $selectedItem) { item in
            NotificationDetailSheet(item: item)
        }
    }
    
}

#Preview {
    let model = AppModel(repository: PreviewRepository())
    NotificationsView()
        .environment(model)
        .task { await model.notifications.load() }
}

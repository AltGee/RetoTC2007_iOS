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
    // Id of the post to open (notifications linked to a post). nil = none open.
    @State private var openPostID: String?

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
                                let readItem = model.notifications.markRead(item.id) ?? item
                                if let postID = item.publicationId {
                                    // Linked to a post: open that post.
                                    openPostID = postID
                                } else {
                                    // No post: show the message in the sheet.
                                    selectedItem = readItem
                                }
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
        // Pull down to read the notifications again.
        .refreshable {
            await model.notifications.load()
        }
        .sheet(item: $selectedItem) { item in
            NotificationDetailSheet(item: item)
        }
        // Pushes the post inside the same NavigationStack (the bell's), with the normal back gesture.
        .navigationDestination(item: $openPostID) { postID in
            LinkedPostView(postID: postID)
        }
    }
    
}

#Preview {
    let model = AppModel(repository: PreviewRepository())
    NotificationsView()
        .environment(model)
        .task { await model.notifications.load() }
}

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
                }
                ForEach(model.notifications.sections, id: \.title) { section in
                    VStack(alignment: .leading, spacing: 10) {
                        VStack(alignment: .leading, spacing: 6) {
                            Rectangle()
                                .fill(Color.ferPrimary)
                                .frame(width: 24,height: 2)
                            Text(section.title.uppercased())
                                .font(.openSansSemiBold(12))
                                .foregroundColor(Color.ferPrimary)
                        }
                        ForEach(section.items) { item in
                            NotificationCardView(item: item) {
                                // markRead returns the updated copy (isRead == true) for the sheet.
                                selectedItem = model.notifications.markRead(item.id) ?? item
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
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

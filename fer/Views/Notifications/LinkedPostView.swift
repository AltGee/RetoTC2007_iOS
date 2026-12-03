//
//  LinkedPostView.swift
//  fer
//
//  Opened when a notification that belongs to a post is tapped. It finds the post by id
//  and shows its normal detail (AnnouncementDetailView). If the post no longer exists
//  (deleted, expired or not published) it says so.
//

import SwiftUI

struct LinkedPostView: View {
    let postID: String

    @Environment(AppModel.self) private var model
    @State private var post: Post?
    @State private var isLoading = true

    var body: some View {
        if let post {
            // Same detail as from Inicio or Anuncios.
            AnnouncementDetailView(announcement: post)
        } else {
            VStack(spacing: 12) {
                if isLoading {
                    ProgressView()
                } else {
                    Image(systemName: "doc.questionmark")
                        .font(.system(size: 36))
                        .foregroundStyle(Color.ferOnSurfaceVariant)
                    Text("Esta publicación ya no está disponible.")
                        .scaledFont(size: 16)
                        .foregroundStyle(Color.ferOnSurfaceVariant)
                        .multilineTextAlignment(.center)
                }
            }
            .padding(20)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.ferBackground)
            .task {
                post = await model.post(id: postID)
                isLoading = false
            }
        }
    }
}

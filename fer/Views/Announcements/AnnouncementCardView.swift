//
//  AnnouncementCardView.swift
//  fer
//
//  Card of a post in a list. Inicio ("Publicaciones recientes") and Anuncios use this same card,
//  so both screens look the same.
//

import SwiftUI

struct AnnouncementCardView: View {

    let announcement: Post

    var body: some View {

        VStack(alignment: .leading, spacing: 10) {

            // Title on the left, "hace 2 días" on the right.
            HStack(alignment: .firstTextBaseline) {

                Text(announcement.title)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Color.ferOnSurface)
                    .multilineTextAlignment(.leading)

                Spacer()

                Text(announcement.relativeDate)
                    .font(.system(size: 13))
                    .foregroundStyle(Color.ferOnSurfaceVariant)
            }

            Text(announcement.description)
                .font(.system(size: 15))
                .foregroundStyle(Color.ferOnSurfaceVariant)
                .lineLimit(3)
                .multilineTextAlignment(.leading)

            // Image only if the post has one.
            // It is an overlay of a fixed-size Color.clear so scaledToFill can't widen the screen.
            if let link = announcement.linkImg {
                Color.clear
                    .frame(maxWidth: .infinity)
                    .frame(height: 180)
                    .overlay(
                        AsyncImage(url: URL(string: link)) { image in
                            image
                                .resizable()
                                .scaledToFill()
                        } placeholder: {
                            Color.ferPrimary.opacity(0.2)
                        }
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .padding(.top, 4)
            }
        }
        .padding(16)
        .background(Color.ferSurface)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .contentShape(Rectangle()) // the whole card is tappable, not only the text
    }
}

#Preview {
    AnnouncementCardView(
        announcement: Post(
            id: "demo",
            title: "Renovación",
            description: "Ya puedes renovar",
            linkImg: nil,
            type: .scholarship,
            publishedAt: Date(),
            expiresAt: nil,
            attachments: []
        )
    )
    .padding()
    .background(Color.ferBackground)
}

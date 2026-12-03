//
//  detalleAnuncioView.swift
//  detalleAnuncio
//
//  Created by Jesus Corona on 24/11/26.
//

import SwiftUI

struct AnnouncementDetailView: View {

    let announcement: Post
    @Environment(AppModel.self) private var model
    @State private var didRegisterView = false

    @Environment(\.dismiss) private var dismiss

    let backgroundColor = Color.ferBackground
    let accentColor = Color.ferPrimary

    var body: some View {

        ScrollView(showsIndicators: false) {

            VStack(alignment: .leading, spacing: 0) {

                if let link = announcement.linkImg {
                    GeometryReader { geometry in
                        AsyncImage(url: URL(string: link)) { image in
                            image
                                .resizable()
                                .scaledToFill()
                        } placeholder: {
                            accentColor.opacity(0.3)
                        }
                        .frame(width: geometry.size.width, height: 300)
                        .clipped()
                    }
                    .frame(height: 300)
                } else {
                    // Post without a picture: no empty block, just room for the back and share buttons.
                    Color.clear.frame(height: 52)
                }
                
                VStack(alignment: .leading, spacing: 16) {

                    VStack(alignment: .leading, spacing: 8) {

                        Rectangle()
                            .fill(accentColor)
                            .frame(width: 26, height: 2)

                        Text(announcement.type.displayName.uppercased())
                            .scaledFont(size: 14, weight: .bold)
                            .tracking(2)
                            .foregroundStyle(accentColor)
                    }

                    Text(announcement.title)
                        .scaledFont(size: 24, weight: .bold)
                        .foregroundStyle(Color.ferOnSurface)

                    Text(announcement.fullDate)
                        .scaledFont(size: 14)
                        .foregroundStyle(Color.ferOnSurfaceVariant)

                    Text(announcement.bodyText)
                        .scaledFont(size: 19)
                        .foregroundStyle(Color.ferOnSurface)
                        .lineSpacing(7)
                        .padding(.top, 8)

                    // Attached files (only if the post has any). Each row opens its link.
                    if !announcement.attachments.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            SectionLabel(text: announcement.attachments.count == 1 ? "Archivo adjunto" : "Archivos adjuntos")

                            ForEach(announcement.attachments, id: \.url) { attachment in
                                AttachmentRow(attachment: attachment)
                            }
                        }
                        .padding(.top, 16)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
                .padding(.top, 6)
                // The photo stays edge to edge; the text goes in the centered column on big screens.
                .readableWidth()
            }
        }
        .background(backgroundColor)
        // With a picture, it goes up behind the clock (edge to edge). Without one, the text
        // starts below the status bar and doesn't scroll under it.
        .ignoresSafeArea(edges: announcement.linkImg == nil ? [] : .top)
        .statusBarBackground(isOn: announcement.linkImg == nil)
        .overlay(alignment: .top) {

            HStack {

                Button {
                    dismiss()
                } label: {
                    Image(systemName: "arrow.left")
                        .font(.system(size: 20))
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                        .background(.black.opacity(0.4))
                        .clipShape(Circle())
                }

                Spacer()

                ShareLink(
                    item: announcement.shareText
                ) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 20))
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                        .background(.black.opacity(0.4))
                        .clipShape(Circle())
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
        .toolbar(.hidden, for: .navigationBar)
        .task {
            guard !didRegisterView else { return }
            didRegisterView = true
            await model.registerView(postID: announcement.id)
        }
    }
}

#Preview {
    AnnouncementDetailView(
        announcement: Post(
            id: "demo",
            title: "Resultados de convocatoria",
            description: "Consulta los resultados y las fechas importantes del proceso de selección...",
            linkImg: nil,
            type: .scholarship,
            publishedAt: Date().addingTimeInterval(-4 * 24 * 60 * 60),
            expiresAt: nil,
            attachments: []
        )
    )
        .environment(AppModel(repository: PreviewRepository()))
}

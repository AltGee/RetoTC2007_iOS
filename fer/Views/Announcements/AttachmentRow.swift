//
//  AttachmentRow.swift
//  fer
//
//  One attached file in the detail of a post: icon, name and an
//  "open" arrow. Tapping the row opens the file's link (Safari shows the PDF).
//

import SwiftUI

struct AttachmentRow: View {

    let attachment: Attachment

    var body: some View {
        // If the link is broken we still show the row, but it does nothing.
        if let url = URL(string: attachment.url) {
            Link(destination: url) {
                rowContent
            }
            .buttonStyle(.plain)
        } else {
            rowContent
        }
    }

    private var rowContent: some View {
        HStack(spacing: 14) {

            // Document icon on a rounded square.
            Image(systemName: "doc.text.fill")
                .font(.system(size: 18))
                .foregroundStyle(Color.ferPrimary)
                .frame(width: 44, height: 44)
                .background(Color.ferPrimaryContainer)
                .clipShape(RoundedRectangle(cornerRadius: 10))

            // Only the name that comes from Firestore.
            Text(attachment.name)
                .scaledFont(size: 16, weight: .semibold)
                .foregroundStyle(Color.ferOnSurface)
                .lineLimit(2)
                .multilineTextAlignment(.leading)

            Spacer()

            // "Opens outside the app" arrow.
            Image(systemName: "arrow.up.right.square")
                .font(.system(size: 18))
                .foregroundStyle(Color.ferOnSurfaceVariant)
        }
        .padding(14)
        .background(Color.ferSurface)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .contentShape(Rectangle()) // the whole row is tappable
        .accessibilityElement(children: .combine)
        .accessibilityHint("Abre el archivo")
    }
}

#Preview {
    AttachmentRow(attachment: Attachment(name: "Calendario Ciclo 2027",
                                         url: "https://fer.org.mx/calendario.pdf"))
        .padding()
        .background(Color.ferBackground)
}


import SwiftUI

struct AnnouncementCardView: View {
    let announcement: Post

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(announcement.title)
                    .font(.headline)
                    .foregroundColor(.gray)

                Spacer()

                Text(announcement.relativeDate)
                    .font(.caption)
                    .foregroundColor(.gray)
            }

            Text(announcement.description)
                .font(.caption)
                .foregroundColor(.gray)
                .lineLimit(2)

            if let link = announcement.linkImg {
                AsyncImage(url: URL(string: link)) { image in
                    image 
                        .resizable()
                        .scaledToFill()
                } placeholder: {
                    Color.gray.opacity(0.2)
                }
                .frame(height: 180)
                    .clipShape(RoundedRectangle(cornerRadius: 15))
            }

            Divider()
        }
        .padding(.vertical, 8)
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
}

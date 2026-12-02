//
//  HomeView.swift
//  fer
//
import SwiftUI

struct HomeView: View {

    @State private var posts: [Post] = []
    private let repository = AppRepository()

    @Binding var notifications: [NotificationItem]

    var body: some View {

        NavigationStack {

            ScrollView(showsIndicators: false) {

                VStack(alignment: .leading, spacing: 20) {

                    header

                    // The first one is the most recent: it gets featured.
                    if let featured = posts.first {

                        SectionLabel(text: "Lo más reciente")

                        NavigationLink {
                            AnnouncementDetailView(announcement: featured)
                        } label: {
                            FeaturedCard(announcement: featured)
                        }
                        .buttonStyle(.plain)
                    }

                    // The rest go in the list below.
                    if posts.count > 1 {

                        SectionLabel(text: "Publicaciones recientes")
                            .padding(.top, 12)

                        ForEach(posts.dropFirst()) { announcement in
                            NavigationLink {
                                AnnouncementDetailView(announcement: announcement)
                            } label: {
                                HomeCard(announcement: announcement)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .background(Color.ferBackground)
            .toolbar(.hidden, for: .navigationBar)
            .task {
                do {
                    posts = try await repository.getPosts(type: .general)
                } catch {
                    print("Error loading posts: \(error)")
                }
            }
        }
    }

    var header: some View {

        HStack {

            Text("Inicio")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundStyle(Color.ferOnSurface)

            Spacer()

            NotificationBell(notifications: $notifications)
        }
        .padding(.top, 8)
    }
}

struct SectionLabel: View {

    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {

            Rectangle()
                .fill(Color.ferPrimary)
                .frame(width: 26, height: 2)

            Text(text.uppercased())
                .font(.system(size: 14, weight: .bold))
                .tracking(2)
                .foregroundStyle(Color.ferPrimary)
        }
    }
}

struct FeaturedCard: View {

    let announcement: Post

    var body: some View {

    
        Color.clear
            .frame(maxWidth: .infinity)
            .frame(height: 300)
            .overlay(
                AsyncImage(url: URL(string: announcement.linkImg ?? "")) { image in
                    image
                        .resizable()
                        .scaledToFill()
                } placeholder: {
                    Color.ferPrimary.opacity(0.2)
                }
            )
       
            .overlay(
                LinearGradient(
                    colors: [.clear, .black.opacity(0.85)],
                    startPoint: .center,
                    endPoint: .bottom
                )
            )
            .overlay(alignment: .bottomLeading) {

                VStack(alignment: .leading, spacing: 6) {

                    Text(announcement.relativeDate)
                        .font(.system(size: 13))
                        .foregroundStyle(.white.opacity(0.8))

                    Text(announcement.title)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.leading)

                    Text(announcement.description)
                        .font(.system(size: 15))
                        .foregroundStyle(.white.opacity(0.85))
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
                .padding(20)
            }
            .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}


struct HomeCard: View {

    let announcement: Post

    var body: some View {

        VStack(alignment: .leading, spacing: 10) {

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
        .contentShape(Rectangle())
    }
}

#Preview {
    HomeView(notifications: .constant(NotificationItem.samples))
}


import SwiftUI

struct AnnouncementsView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var feed = model.announcements
        NavigationStack {
            VStack(spacing: 16) {
                // Same header as the other tabs (title + bell).
                ScreenHeader(title: "Anuncios")
                    .padding(.horizontal, 20)

                Picker("Opciones", selection: $feed.type) {
                    Text("Becarios").tag(PostType.scholarship)
                    Text("Aspirantes").tag(PostType.applicants)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 20)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        // Loading / error (with "Reintentar") / empty message.
                        FeedStatus(state: feed.state, isEmpty: feed.posts.isEmpty) {
                            await feed.load(force: true)
                        }
                        ForEach(feed.posts) { anuncio in
                            NavigationLink {
                                AnnouncementDetailView(announcement: anuncio)
                            } label: {
                                AnnouncementCardView(announcement: anuncio)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 24)
                }
            }
            .background(Color.ferBackground)
            .toolbar(.hidden, for: .navigationBar)
            .task(id: feed.type) {
                await feed.load()
            }
        }
    }


}

#Preview {
    AnnouncementsView()
        .environment(AppModel(repository: PreviewRepository()))
}

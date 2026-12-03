
import SwiftUI

struct AnnouncementsView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var feed = model.announcements
        NavigationStack {
            VStack(spacing: 0) {
                HStack {
                    Text("Anuncios")
                        .font(.largeTitle)
                        .fontWeight(.bold)

                    Spacer()

                    NotificationBell()
                }
                .padding()

                Picker("Opciones", selection: $feed.type) {
                    Text("Becarios").tag(PostType.scholarship)
                    Text("Aspirantes").tag(PostType.applicants)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                ScrollView {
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
                    .padding()
                }
            }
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

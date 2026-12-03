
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
                    .readableWidth()

                Picker("Opciones", selection: $feed.type) {
                    Text("Becarios").tag(PostType.scholarship)
                    Text("Aspirantes").tag(PostType.applicants)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 20)
                .readableWidth()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        // Loading / error (with "Reintentar") / empty message.
                        FeedStatus(state: feed.state, isEmpty: feed.posts.isEmpty) {
                            await feed.load(force: true)
                        } skeleton: {
                            LazyVGrid(columns: Layout.cardColumns, spacing: 20) {
                                SkeletonCard()
                                SkeletonCard()
                            }
                        }
                        // One column on iPhone, two on big screens (see Layout.cardColumns).
                        LazyVGrid(columns: Layout.cardColumns, spacing: 20) {
                            ForEach(feed.posts) { anuncio in
                                NavigationLink {
                                    AnnouncementDetailView(announcement: anuncio)
                                } label: {
                                    AnnouncementCardView(announcement: anuncio)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 24)
                    // Centered column on big screens (iPad, landscape).
                    .readableWidth()
                }
                // Pull down to read Firestore again (the list stays while it loads).
                .refreshable {
                    await feed.refresh()
                }
            }
            .background(Color.ferBackground)
            .toolbar(.hidden, for: .navigationBar)
            .withTabBar() // only on this first screen: the detail covers it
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

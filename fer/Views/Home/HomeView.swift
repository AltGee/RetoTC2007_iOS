//
//  HomeView.swift
//  fer
//
import SwiftUI

struct HomeView: View {

    @Environment(AppModel.self) private var model

    var body: some View {

        NavigationStack {

            ScrollView(showsIndicators: false) {

                VStack(alignment: .leading, spacing: 20) {

                    // Same header as the other tabs (title + bell).
                    ScreenHeader(title: "Inicio")
                    // Loading / error (with "Reintentar") / empty message.
                    FeedStatus(state: model.home.state, isEmpty: model.home.posts.isEmpty) {
                        await model.home.load(force: true)
                    } skeleton: {
                        // Same layout as the loaded screen: featured card, then the list.
                        VStack(alignment: .leading, spacing: 20) {
                            SectionLabel(text: "Lo más reciente")
                            SkeletonFeaturedCard()
                            SectionLabel(text: "Publicaciones recientes")
                                .padding(.top, 12)
                            SkeletonCard()
                        }
                    }

                    // The first one is the most recent: it gets featured.
                    if let featured = model.home.featured {

                        SectionLabel(text: "Lo más reciente")

                        NavigationLink {
                            AnnouncementDetailView(announcement: featured)
                        } label: {
                            FeaturedCard(announcement: featured)
                        }
                        .buttonStyle(.plain)
                    }

                    // The rest go in the list below.
                    if !model.home.recent.isEmpty {

                        SectionLabel(text: "Publicaciones recientes")
                            .padding(.top, 12)

                        // One column on iPhone, two on big screens (see Layout.cardColumns).
                        LazyVGrid(columns: Layout.cardColumns, spacing: 20) {
                            ForEach(model.home.recent) { announcement in
                                NavigationLink {
                                    AnnouncementDetailView(announcement: announcement)
                                } label: {
                                    AnnouncementCardView(announcement: announcement)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
                // Centered column on big screens (iPad, landscape).
                .readableWidth()
            }
            .background(Color.ferBackground)
            // Pull down to read Firestore again (the list stays while it loads).
            .refreshable {
                await model.home.refresh()
            }
            // The cards no longer scroll under the clock and the battery.
            .statusBarBackground()
            .toolbar(.hidden, for: .navigationBar)
            .withTabBar() // only on this first screen: the detail covers it
            .task {
                // Reads Firestore only the first time; coming back to the tab keeps the list.
                await model.home.load()
            }
        }
    }
}

// SectionLabel now lives in Views/Components/SectionLabel.swift (shared by every screen).

struct FeaturedCard: View {

    let announcement: Post

    var body: some View {

    
        Color.clear
            .frame(maxWidth: .infinity)
            .frame(height: 300)
            .overlay {
                if let link = announcement.linkImg {
                    AsyncImage(url: URL(string: link)) { image in
                        image
                            .resizable()
                            .scaledToFill()
                    } placeholder: {
                        Color.ferPrimary.opacity(0.2)
                    }
                } else {
                    // Post without a picture: the Fundación's blue, so it doesn't look like a missing image.
                    Color.ferNavy
                }
            }
       
            .overlay(
                LinearGradient(
                    colors: [.clear, .black.opacity(0.85)],
                    // Starts in the upper part so the text stays readable when it grows
                    // (text size "Grande" / "Muy Grande" makes it take more room).
                    startPoint: UnitPoint(x: 0.5, y: 0.2),
                    endPoint: .bottom
                )
            )
            .overlay(alignment: .bottomLeading) {

                VStack(alignment: .leading, spacing: 6) {

                    Text(announcement.fullDate)
                        .scaledFont(size: 13)
                        .foregroundStyle(.white.opacity(0.8))

                    Text(announcement.title)
                        .scaledFont(size: 22, weight: .bold)
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.leading)

                    Text(announcement.bodyText)
                        .scaledFont(size: 15)
                        .foregroundStyle(.white.opacity(0.85))
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
                .padding(20)
            }
            .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}


#Preview {
    HomeView()
        .environment(AppModel(repository: PreviewRepository()))
}

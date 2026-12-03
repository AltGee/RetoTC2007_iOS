
import SwiftUI

struct AnnouncementsView: View {
    @State private var selection = 0
    @State private var posts: [Post] = []
    private let repository = AppRepository()

    @Binding var notifications: [NotificationItem]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HStack {
                    Text("Anuncios")
                        .font(.largeTitle)
                        .fontWeight(.bold)

                    Spacer()

                    NotificationBell(notifications: $notifications)
                }
                .padding()

                Picker("Opciones", selection: $selection) {
                    Text("Becarios").tag(0)
                    Text("Aspirantes").tag(1)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                ScrollView {
                    VStack(spacing: 20) {
                        ForEach( posts ) { anuncio in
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
            .task (id: selection) {
                await loadPosts()
            }
        }
    }

    func loadPosts() async {
        let type: PostType = selection == 0 ? .scholarship : .applicants
        do {
            posts = try await repository.getPosts(type: type)
        } catch {
            print("Error loading posts: \(error)")
            posts = []
        }
    }
}

#Preview {
    AnnouncementsView(notifications: .constant(NotificationItem.samples))
}

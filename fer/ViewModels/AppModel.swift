//
//  AppModel.swift
//  fer
//
//  The one object shared by the whole app. ferApp creates it and passes it with .environment,
//  so every view reads the same ViewModels (what is read in one tab stays read in the others).
//

import SwiftUI

@MainActor @Observable
final class AppModel {
    // One ViewModel per list of the app.
    let home: FeedViewModel                    // Inicio: only "general" posts
    let announcements: FeedViewModel           // Anuncios: Becarios or Aspirantes (its Picker)
    let notifications: NotificationsViewModel  // the bell, shared by the three tabs

    private let repository: any FerRepository

    // registerOpen() must count only once per app start.
    private var didRegisterOpen = false

    // repository: AppRepository (Firestore) in the app, PreviewRepository in the previews.
    init(repository: any FerRepository) {
        self.repository = repository
        home = FeedViewModel(type: .general, repository: repository)
        // Anuncios opens on Aspirantes if the user only follows Aspirantes (like Android).
        announcements = FeedViewModel(type: Interests.preferredAnnouncementsType(), repository: repository)
        notifications = NotificationsViewModel(repository: repository)
    }

    // Adds 1 to usage/{day}.appOpens. Errors are ignored: it's only a statistic.
    func registerOpen() async {
        guard !didRegisterOpen else { return }
        didRegisterOpen = true
        try? await repository.registerAppOpen()
    }

    // Finds a post by id (used by notifications linked to a post).
    // First it looks in the lists already loaded, so it doesn't read Firestore again.
    func post(id: String) async -> Post? {
        let loaded = home.posts + announcements.posts
        if let post = loaded.first(where: { $0.id == id }) { return post }
        return try? await repository.getPost(id: id)
    }

    // Adds 1 to the views of a post when its detail is opened.
    func registerView(postID: String) async {
        try? await repository.registerView(postId: postID)
    }
}

//
//  PreviewRepository.swift
//  fer
//
//  Fake repository for the Xcode previews: it never touches Firebase.
//  The app itself uses AppRepository.
//

import Foundation

struct PreviewRepository: FerRepository {

    // No posts: the previews show the "No hay resultados." state.
    func getPosts(type: PostType?) async throws -> [Post] { [] }

    // No posts, so no post can be found by id either.
    func getPost(id: String) async throws -> Post? { nil }

    // The sample notifications (SampleNotifications.swift), converted to the Firestore model.
    func getNotifications(types: [PostType]) async throws -> [FerNotification] {
        NotificationItem.samples.map {
            FerNotification(id: $0.id, publicationId: nil, title: $0.title,
                            message: $0.message, type: .general, date: $0.creationDate)
        }
    }

    // Statistics do nothing in the previews.
    func registerView(postId: String) async throws {}
    func registerAppOpen() async throws {}
}

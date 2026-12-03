//
//  FerRepository.swift
//  fer
//
//  Everything the ViewModels can ask for. They only know this protocol, not Firestore,
//  so the previews can use PreviewRepository instead of AppRepository.
//

import Foundation

protocol FerRepository {
    // Published posts, newest first. type nil = all divisions.
    func getPosts(type: PostType?) async throws -> [Post]

    // One published post by its id (nil if it was deleted or is not published).
    func getPost(id: String) async throws -> Post?

    // Notifications for the given divisions, newest first.
    func getNotifications(types: [PostType]) async throws -> [FerNotification]

    // Statistics for the admin panel.
    func registerView(postId: String) async throws
    func registerAppOpen() async throws
}

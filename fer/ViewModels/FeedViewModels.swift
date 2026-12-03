//
//  FeedViewModels.swift
//  fer
//
//  ViewModels for the lists of the app: the posts of Inicio/Anuncios and the notifications.
//  The views only read these properties and call load() / markRead(); Firestore stays in the repository.
//

import Foundation
import Observation

// What a list is doing right now. FeedStatus turns it into text on screen.
enum LoadState {
    case loading, loaded, failed
}

// MARK: - Posts (Inicio and Anuncios)

@MainActor @Observable
final class FeedViewModel {
    private let repository: any FerRepository

    // Which division to show. Anuncios changes it with its Picker.
    var type: PostType

    // Posts already loaded, newest first.
    private(set) var posts: [Post] = []
    private(set) var state = LoadState.loading

    // The type that `posts` belongs to (nil = nothing loaded yet).
    private var loadedType: PostType?

    init(type: PostType, repository: any FerRepository) {
        self.type = type
        self.repository = repository
    }

    // The newest post is shown big in Inicio ("Lo más reciente").
    var featured: Post? { posts.first }

    // The rest go in the list below it ("Publicaciones recientes").
    var recent: ArraySlice<Post> { posts.dropFirst() }

    // Loads the posts of `type`.
    // force: false → if this type is already loaded, do nothing (switching tabs doesn't read Firestore again).
    // force: true  → always read again (the "Reintentar" button).
    func load(force: Bool = false) async {
        let requestedType = type

        // Already showing this type: keep the list as it is.
        if !force, state == .loaded, loadedType == requestedType {
            return
        }

        state = .loading
        posts = []
        do {
            let result = try await repository.getPosts(type: requestedType)
            // If the user changed the Picker while waiting, this answer is old: ignore it.
            guard !Task.isCancelled, type == requestedType else { return }
            posts = result
            loadedType = requestedType
            state = .loaded
        } catch {
            guard !Task.isCancelled, type == requestedType else { return }
            state = .failed
        }
    }

    // Pull to refresh: reads again but keeps the current list on screen while it waits
    // (load(force:) would empty it and show the gray cards). If it fails, the old list stays.
    func refresh() async {
        let requestedType = type
        guard let result = try? await repository.getPosts(type: requestedType),
              !Task.isCancelled, type == requestedType else { return }
        posts = result
        loadedType = requestedType
        state = .loaded
    }
}

// MARK: - Notifications (the bell)

@MainActor @Observable
final class NotificationsViewModel {
    private let repository: any FerRepository

    // Ids already read. They are saved on the phone (UserDefaults), so they stay read
    // after closing the app, and a new load() doesn't mark them as unread again.
    // (The screen never shows this set directly, so SwiftUI doesn't need to watch it.)
    @ObservationIgnored private var readIDs: Set<String> {
        didSet { UserDefaults.standard.set(Array(readIDs), forKey: Self.readIDsKey) }
    }
    private static let readIDsKey = "readNotificationIds" // same name as in the Android app

    private(set) var items: [NotificationItem]
    private(set) var state = LoadState.loading

    init(repository: any FerRepository, items: [NotificationItem] = []) {
        self.repository = repository
        self.items = items
        let saved = UserDefaults.standard.stringArray(forKey: Self.readIDsKey) ?? []
        readIDs = Set(saved).union(items.filter(\.isRead).map(\.id))
    }

    // True when at least one notification has not been read: the bell shows a dot.
    var hasUnread: Bool { items.contains { !$0.isRead } }

    // Groups the notifications by section ("Hoy", "Esta semana"...),
    // keeping the sections in the same order they first appear in `items`.
    var sections: [(title: String, items: [NotificationItem])] {
        var result: [(title: String, items: [NotificationItem])] = []

        for item in items {
            if let index = result.firstIndex(where: { $0.title == item.sectionTitle }) {
                // The section already exists: add the item to it.
                result[index].items.append(item)
            } else {
                // First item of this section: create it.
                result.append((title: item.sectionTitle, items: [item]))
            }
        }
        return result
    }

    // Marks one notification as read and returns it already updated
    // (so the detail sheet receives the version with isRead == true).
    @discardableResult
    func markRead(_ id: String) -> NotificationItem? {
        guard let index = items.firstIndex(where: { $0.id == id }) else { return nil }
        readIDs.insert(id)
        items[index].isRead = true
        return items[index]
    }

    // Reads the notifications of the three divisions.
    func load() async {
        state = .loading
        do {
            let result = try await repository.getNotifications(types: PostType.allCases)
            guard !Task.isCancelled else { return }
            items = result.map {
                var item = NotificationItem(from: $0)
                item.isRead = readIDs.contains(item.id) // keep what was already read
                return item
            }
            // Forget the ids of notifications that no longer come (deleted or too old), so the
            // saved list doesn't grow forever. Only after a successful load, like Android.
            readIDs.formIntersection(items.map(\.id))
            state = .loaded
        } catch {
            if !Task.isCancelled { state = .failed }
        }
    }
}

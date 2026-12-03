//
//  AppRepository.swift
//  fer
//
//  Swift version of AppRepository.kt (Android). Same collections, same queries.
//

import Foundation
import FirebaseFirestore

final class AppRepository: FerRepository {
    private let db = Firestore.firestore()

    // Max docs per query to keep reads and cost low.
    private let pageSize = 20

    // MARK: Posts

    // Always filter by status == "published" or the rules reject the query
    func getPosts(type: PostType? = nil) async throws -> [Post] {
        var query: Query = db.collection("publications")
            .whereField("status", isEqualTo: "published")
        if let type = type {
            query = query.whereField("type", isEqualTo: type.rawValue)
        }

        let snapshot = try await query
            .order(by: "publishedAt", descending: true)
            .limit(to: pageSize)
            .getDocuments()

        let now = Date()
        return snapshot.documents
            .compactMap { toPost($0) }
            .filter { $0.isActive(now: now) }
    }

    func getPost(id: String) async throws -> Post? {
        let doc = try await db.collection("publications").document(id).getDocument()
        guard doc.get("status") as? String == "published" else { return nil }
        // An expired post is not shown either (same rule as the lists in getPosts),
        // so an old notification says "ya no está disponible" instead of opening it.
        guard let post = toPost(doc), post.isActive(now: Date()) else { return nil }
        return post
    }

    // Call once when a post is opened: views +1 and viewsByMonth +1 in the same write
    func registerView(postId: String) async throws {
        let month = format(Date(), "yyyy-MM") // e.g. 2026-12
        try await db.collection("publications").document(postId).updateData([
            "views": FieldValue.increment(Int64(1)),
            "viewsByMonth.\(month)": FieldValue.increment(Int64(1)) // dot notation so it doesn't overwrite other months
        ])
    }

    // MARK: Usage

    // Call once per app start, the panel uses it to estimate the Firebase usage
    func registerAppOpen() async throws {
        let day = format(Date(), "yyyy-MM-dd") // e.g. 2026-12-01
        try await db.collection("usage").document(day)
            .setData(["appOpens": FieldValue.increment(Int64(1))], merge: true)
    }

    // MARK: Notifications

    // types = user's interests (all three by default). Index: target + date desc
    func getNotifications(types: [PostType] = PostType.allCases) async throws -> [FerNotification] {
        if types.isEmpty { return [] }

        let snapshot = try await db.collection("notifications")
            .whereField("target", in: types.map { $0.rawValue })
            .order(by: "date", descending: true)
            .limit(to: pageSize)
            .getDocuments()

        return snapshot.documents.map { doc in
            let data = doc.data()
            return FerNotification(
                id: doc.documentID,
                publicationId: data["publicationId"] as? String,
                title: data["title"] as? String ?? "",
                message: data["message"] as? String ?? "",
                type: PostType(firestore: data["target"] as? String),
                date: (data["date"] as? Timestamp)?.dateValue() ?? Date(timeIntervalSince1970: 0)
            )
        }
    }

    // MARK: Firestore -> models

    private func toPost(_ doc: DocumentSnapshot) -> Post? {
        let data = doc.data() ?? [:]
        guard let title = data["title"] as? String,
              let published = data["publishedAt"] as? Timestamp else { return nil }

        let documents = data["documents"] as? [[String: Any]] ?? []
        let attachments = documents.compactMap { d -> Attachment? in
            guard let url = d["url"] as? String else { return nil }
            return Attachment(name: d["name"] as? String ?? "Documento", url: url)
        }

        let link = data["linkImg"] as? String
        return Post(
            id: doc.documentID,
            title: title,
            description: data["description"] as? String ?? "",
            linkImg: (link?.isEmpty ?? true) ? nil : link,
            type: PostType(firestore: data["type"] as? String),
            publishedAt: published.dateValue(),
            expiresAt: (data["expiresAt"] as? Timestamp)?.dateValue(),
            attachments: attachments
        )
    }

    private func format(_ date: Date, _ pattern: String) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = pattern
        return formatter.string(from: date)
    }
}

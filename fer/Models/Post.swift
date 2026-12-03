//
//  Post.swift
//  fer
//
//  Same models as the Android app (mx.fer.app.model), read from Firestore.
//

import Foundation

// Matches the "type" field in Firestore
enum PostType: String, CaseIterable {
    case general = "general"
    case scholarship = "scholars"
    case applicants = "applicants"

    // Unknown or missing values fall back to general so a bad document still shows up
    init(firestore value: String?) {
        self = PostType(rawValue: value ?? "") ?? .general
    }

    // Text shown in the UI
    var displayName: String {
        switch self {
        case .general: return "Generales"
        case .scholarship: return "Becarios"
        case .applicants: return "Aspirantes"
        }
    }
}

// File linked from a post (for now only PDFs, opened by URL)
struct Attachment {
    let name: String
    let url: String
}

// A document of the "publications" collection
struct Post: Identifiable {
    let id: String          // Firestore document id
    let title: String
    let description: String
    let linkImg: String?    // image URL, nil if the post has no image
    let type: PostType
    let publishedAt: Date
    let expiresAt: Date?    // nil = never expires
    let attachments: [Attachment]

    // Description without the links of its attachments. The web panel pastes those
    // links into the text too, but the app already shows them as file cards.
    var bodyText: String {
        var text = description
        for attachment in attachments where !attachment.url.isEmpty {
            text = text.replacingOccurrences(of: attachment.url, with: "")
        }
        return text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // Text sent by the share button: title, body and, at the end, the link of each
    // attached file with its name ("formulario: https://...").
    var shareText: String {
        var text = "\(title)\n\n\(bodyText)"
        for attachment in attachments where !attachment.url.isEmpty {
            text += "\n\n\(attachment.name): \(attachment.url)"
        }
        return text
    }

    // A post stays visible until its expiry date
    func isActive(now: Date = Date()) -> Bool {
        guard let expiresAt = expiresAt else { return true }
        return expiresAt > now
    }

    // "hace 1 hora", "hace 1 semana"... like the mock data in the views
    var relativeDate: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = Locale(identifier: "es_MX")
        return formatter.localizedString(for: publishedAt, relativeTo: Date())
    }
}

// A document of the "notifications" collection
struct FerNotification: Identifiable {
    let id: String
    let publicationId: String?
    let title: String
    let message: String
    let type: PostType
    let date: Date
}

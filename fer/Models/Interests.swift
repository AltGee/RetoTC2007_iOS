//
//  Interests.swift
//  fer
//
//  The divisions the user follows ("Temas de interés"). The onboarding (InterestsView) and
//  Preferencias save them with @AppStorage; this reads the same keys from code that is not a view.
//  Like in the Android app, they decide two things:
//    - which push notifications arrive (one Firebase topic per division, see PushNotifications.swift)
//    - which tab Anuncios opens on (Aspirantes if the user only follows Aspirantes)
//  The bell's list and the feeds still show every division.
//

import Foundation

enum Interests {
    // Same keys as InterestsView and PreferenceView.
    static let generalKey = "interestGeneral"
    static let scholarshipKey = "interestScholarship"
    static let applicantsKey = "interestApplicants"

    // The divisions the user follows. A key that was never saved counts as followed,
    // the same default (true) as the switches.
    static func chosen() -> Set<PostType> {
        let defaults = UserDefaults.standard
        var result: Set<PostType> = []
        if defaults.object(forKey: generalKey) as? Bool ?? true { result.insert(.general) }
        if defaults.object(forKey: scholarshipKey) as? Bool ?? true { result.insert(.scholarship) }
        if defaults.object(forKey: applicantsKey) as? Bool ?? true { result.insert(.applicants) }
        return result
    }

    // First tab of Anuncios: Aspirantes only when the user follows Aspirantes and not Becarios.
    static func preferredAnnouncementsType() -> PostType {
        let chosen = chosen()
        return chosen.contains(.applicants) && !chosen.contains(.scholarship) ? .applicants : .scholarship
    }
}

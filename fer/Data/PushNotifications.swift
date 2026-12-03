//
//  PushNotifications.swift
//  fer
//
//  Push notifications with Firebase Cloud Messaging, the same way as the Android app:
//  the web panel sends each post to a "topic" named like its division ("general", "scholars",
//  "applicants"), and the phone subscribes only to the topics of the divisions the user follows,
//  and only while "Notificaciones push" is on.
//

import SwiftUI
import UserNotifications
import FirebaseMessaging

// MARK: - App delegate

// Push notifications still go through UIKit's app delegate. ferApp connects this class
// with @UIApplicationDelegateAdaptor. (FirebaseApp.configure() already ran in ferApp.init.)
final class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate, MessagingDelegate {

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        Messaging.messaging().delegate = self
        // Asks Apple for this phone's push address (the "APNs token"). It doesn't show any alert:
        // the permission alert is the one in the onboarding / Preferencias.
        application.registerForRemoteNotifications()
        return true
    }

    // Apple gave us the APNs token: Firebase needs it to deliver to this phone.
    func application(_ application: UIApplication,
                     didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        Messaging.messaging().apnsToken = deviceToken
    }

    func application(_ application: UIApplication,
                     didFailToRegisterForRemoteNotificationsWithError error: Error) {
        print("Push: could not register with APNs:", error.localizedDescription)
    }

    // Firebase has its own token for this phone (new, or it changed). Topics can only be
    // subscribed once it exists, so we sync them again here.
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        Task { await PushTopics.sync() }
    }

    // A notification arrived while the app is open: show it as a banner anyway
    // (without this, iOS hides it when the app is in front).
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }
}

// MARK: - Topics

enum PushTopics {
    // Subscribes to the topics of the divisions the user follows and unsubscribes from the rest.
    // With "Notificaciones push" off, it unsubscribes from all of them. Same as updateTopics on Android.
    static func sync() async {
        let pushOn = UserDefaults.standard.bool(forKey: "notificationsEnabled")
        let wanted = pushOn ? Interests.chosen() : []

        for type in PostType.allCases {
            let topic = type.rawValue // "general", "scholars", "applicants": the names the panel sends to
            do {
                if wanted.contains(type) {
                    try await Messaging.messaging().subscribe(toTopic: topic)
                } else {
                    try await Messaging.messaging().unsubscribe(fromTopic: topic)
                }
            } catch {
                // Usually there's no Firebase token yet; messaging(_:didReceiveRegistrationToken:)
                // calls sync() again when it arrives.
                print("Push: topic \(topic) not updated:", error.localizedDescription)
            }
        }
    }
}

// MARK: - Keeping it up to date

// Added once in ferApp. Syncs the topics when the app starts and every time the push switch
// or an interest changes, and turns the switch off if the user blocked notifications in iOS Settings.
struct PushTopicsSync: ViewModifier {
    @AppStorage("notificationsEnabled") private var notificationsEnabled = false
    @AppStorage(Interests.generalKey) private var general = true
    @AppStorage(Interests.scholarshipKey) private var scholarship = true
    @AppStorage(Interests.applicantsKey) private var applicants = true

    @Environment(\.scenePhase) private var scenePhase

    func body(content: Content) -> some View {
        content
            // The id changes when any of the four values changes, and that runs the task again.
            .task(id: "\(notificationsEnabled)-\(general)-\(scholarship)-\(applicants)") {
                await PushTopics.sync()
            }
            // Coming back to the app (maybe from iOS Settings): check the permission again.
            .onChange(of: scenePhase) { _, phase in
                if phase == .active {
                    Task { await turnOffIfBlocked() }
                }
            }
    }

    // If iOS doesn't allow notifications, the switch must not say they are on.
    private func turnOffIfBlocked() async {
        guard notificationsEnabled else { return }
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        if settings.authorizationStatus == .denied {
            notificationsEnabled = false
        }
    }
}

extension View {
    func syncPushTopics() -> some View {
        modifier(PushTopicsSync())
    }
}

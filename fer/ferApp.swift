//
//  ferApp.swift
//  fer
//
//  Created by Jesus Corona on 25/11/26.
//

import SwiftUI
import UIKit   // For UIView.setAnimationsEnabled ("Reducir el movimiento").
import FirebaseCore

@main
struct ferApp: App {
    // Push notifications need UIKit's app delegate (see PushNotifications.swift).
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    @State private var model: AppModel

    // Theme chosen in Preferencias (Sistema / Claro / Oscuro). Same key as PreferenceView.
    @AppStorage("appearance") private var appearance = AppAppearance.system

    // Text size chosen in Preferencias (Normal / Grande / Muy Grande). Same key as PreferenceView.
    @AppStorage("textSize") private var textSize = AppTextSize.normal

    // "Reducir el movimiento" switch in Preferencias. Same key as PreferenceView.
    @AppStorage("reduceMotion") private var reduceMotion = false

    init() {
        FirebaseApp.configure()
        _model = State(initialValue: AppModel(repository: AppRepository()))
        // Segmented Pickers are UIKit: they get OpenSans here (see Font.swift).
        OpenSansName.applyToUIKitControls()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(model)
                // OpenSans (the Fundación's font) for every text that doesn't set its own font.
                .font(.openSans(.body))
                // Applies the chosen theme to the whole app (nil = follow the iPhone).
                .preferredColorScheme(appearance.colorScheme)
                // Applies the chosen text size to every text style and .scaledFont in the app.
                .dynamicTypeSize(textSize.range)
                // When "Reducir el movimiento" is on, every SwiftUI change happens at once:
                // this removes the animation of any withAnimation or .animation in the app.
                .transaction { transaction in
                    if reduceMotion {
                        transaction.animation = nil
                        transaction.disablesAnimations = true
                    }
                }
                // The line above only reaches SwiftUI. Pushing a screen, opening a sheet or an
                // alert is drawn by UIKit underneath, so we also switch UIKit animations off.
                // onAppear covers the app launch; onChange covers flipping the switch.
                .onAppear {
                    UIView.setAnimationsEnabled(!reduceMotion)
                }
                .onChange(of: reduceMotion) { _, isOn in
                    UIView.setAnimationsEnabled(!isOn)
                }
                .task {
                    await model.registerOpen()
                }
                // Push topics follow the "Notificaciones push" switch and the interests.
                .syncPushTopics()
        }
    }
}

//
//  ferApp.swift
//  fer
//
//  Created by Jesus Corona on 25/11/26.
//

import SwiftUI
import FirebaseCore

@main
struct ferApp: App {
    @State private var model: AppModel

    // Theme chosen in Preferencias (Sistema / Claro / Oscuro). Same key as PreferenceView.
    @AppStorage("appearance") private var appearance = AppAppearance.system

    // Text size chosen in Preferencias (Normal / Grande / Muy Grande). Same key as PreferenceView.
    @AppStorage("textSize") private var textSize = AppTextSize.normal

    init() {
        FirebaseApp.configure()
        _model = State(initialValue: AppModel(repository: AppRepository()))
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(model)
                // Applies the chosen theme to the whole app (nil = follow the iPhone).
                .preferredColorScheme(appearance.colorScheme)
                // Applies the chosen text size to every text style and .scaledFont in the app.
                .dynamicTypeSize(textSize.range)
                .task {
                    await model.registerOpen()
                }
        }
    }
}

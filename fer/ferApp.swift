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
                .task {
                    await model.registerOpen()
                }
        }
    }
}

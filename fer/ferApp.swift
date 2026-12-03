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

    init() {
        FirebaseApp.configure()
        _model = State(initialValue: AppModel(repository: AppRepository()))
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(model)
                .task {
                    await model.registerOpen()
                }
        }
    }
}

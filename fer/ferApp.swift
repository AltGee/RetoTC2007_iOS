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
    init() {
        FirebaseApp.configure()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .task{
                    try? await AppRepository().registerAppOpen()
                }
        }
    }
}

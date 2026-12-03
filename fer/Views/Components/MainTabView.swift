//
//  MainTabView.swift
//  fer
//
//  Created by Jesus Corona on 26/11/26.
//


import SwiftUI

struct MainTabView: View {
    @State private var seleccion: AppTab = .anuncios

    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(spacing: 0) {
            Group {
                switch seleccion {
                case .anuncios:
                    AnnouncementsView()

                case .inicio:
                    HomeView()

                case .preferencias:
                    PreferenceView(
                        showDummtTopBar: true,
                        showDummyBottomBar: false
                    )
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            // Each tab's first screen draws FerTabBar itself (see TabBarInset.swift),
            // so pushed screens slide over it.
            .environment(\.selectedTab, $seleccion)
        }
        .task {
            await model.notifications.load()
        }
    }

}

#Preview {
    MainTabView()
        .environment(AppModel(repository: PreviewRepository()))
}

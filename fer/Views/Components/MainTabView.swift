//
//  MainTabView.swift
//  fer
//
//  Created by Jesus Corona on 26/11/26.
//


import SwiftUI

struct MainTabView: View {
    // The app opens on Inicio, the middle tab.
    @State private var seleccion: AppTab = .inicio

    @Environment(AppModel.self) private var model

    var body: some View {
        // The three tabs stay alive, one on top of the other, and only the selected one is shown.
        // That way each tab keeps its scroll position and its open screen when you come back,
        // like the iOS tab bar does (a switch would rebuild the tab from zero every time).
        ZStack {
            tab(.anuncios) { AnnouncementsView() }
            tab(.inicio) { HomeView() }
            tab(.preferencias) {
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
        .task {
            await model.notifications.load()
        }
    }

    // One tab: visible and touchable only when it is the selected one.
    // Hidden tabs are also hidden from VoiceOver.
    private func tab<Content: View>(_ tab: AppTab, @ViewBuilder content: () -> Content) -> some View {
        let isSelected = seleccion == tab
        return content()
            .opacity(isSelected ? 1 : 0)
            .allowsHitTesting(isSelected)
            .accessibilityHidden(!isSelected)
    }
}

#Preview {
    MainTabView()
        .environment(AppModel(repository: PreviewRepository()))
}

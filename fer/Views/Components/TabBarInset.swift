//
//  TabBarInset.swift
//  fer
//
//  Puts FerTabBar at the bottom of the first screen of each tab (inside its NavigationStack).
//  Pushed screens (post detail, notifications) don't call it, so when they open they
//  slide over the bar and cover it, like iOS does with its own tab bar.
//

import SwiftUI

extension EnvironmentValues {
    // The selected tab. MainTabView owns it and passes it down so every screen's bar can change it.
    @Entry var selectedTab: Binding<AppTab> = .constant(.inicio)
}

private struct TabBarInset: ViewModifier {
    @Environment(\.selectedTab) private var selectedTab

    func body(content: Content) -> some View {
        // safeAreaInset: the screen's content ends above the bar instead of going behind it.
        content.safeAreaInset(edge: .bottom, spacing: 0) {
            FerTabBar(seleccion: selectedTab)
        }
    }
}

extension View {
    // Use it only on the root screen of a tab, inside its NavigationStack.
    func withTabBar() -> some View {
        modifier(TabBarInset())
    }
}

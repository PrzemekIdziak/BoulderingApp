//
//  MainTabView.swift
//  BoulderingApp
//
//  Created by Przemyslaw Idziak on 23/12/2026.
//

import SwiftUI

enum AppTab: Hashable {
    case home
    case routes
    case addRoute
    case profile
}

struct MainTabView: View {
    @State private var selectedTab: AppTab = .home

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab("Home", systemImage: "house.fill", value: .home) {
                NavigationStack {
                    tabPlaceholder(title: "Bouldering App", subtitle: "Dashboard coming soon")
                }
                .toolbarBackground(Color.appCard, for: .tabBar)
            }

            Tab("Routes", systemImage: "figure.climbing", value: .routes) {
                NavigationStack {
                    RouteListView()
                }
                .toolbarBackground(Color.appCard, for: .tabBar)
            }

            Tab("Add Route", systemImage: "plus.circle.fill", value: .addRoute) {
                NavigationStack {
                    tabPlaceholder(title: "Add Route", subtitle: "Add route form coming soon")
                }
                .toolbarBackground(Color.appCard, for: .tabBar)
            }

            Tab("Profile", systemImage: "person.circle.fill", value: .profile) {
                NavigationStack {
                    tabPlaceholder(title: "Profile", subtitle: "Profile & grade pyramid coming soon")
                }
                .toolbarBackground(Color.appCard, for: .tabBar)
            }
        }
        .tint(.appGreen)
    }

    private func tabPlaceholder(title: String, subtitle: String) -> some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()
            Text(subtitle)
                .foregroundStyle(.secondary)
        }
        .navigationTitle(title)
    }
}

#Preview {
    MainTabView()
        .preferredColorScheme(.dark)
}

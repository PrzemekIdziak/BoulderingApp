//
//  MainTabView.swift
//  BoulderingApp
//
//  Created by Przemyslaw Idziak on 23/12/2026.
//

import SwiftData
import SwiftUI

enum AppTab: Hashable {
    case home
    case routes
    case addRoute
    case profile
}

struct MainTabView: View {
    @Environment(\.modelContext) private var modelContext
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
                    RouteListView(modelContext: modelContext)
                }
                .toolbarBackground(Color.appCard, for: .tabBar)
            }

            Tab("Add Route", systemImage: "plus.circle.fill", value: .addRoute) {
                NavigationStack {
                    AddRouteView(modelContext: modelContext) {
                        selectedTab = .routes
                    }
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
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Route.self, Shoe.self, configurations: config)
    let sample1 = Route(
        name: "Cool Slab",
        grade: Grade(baseScore: 567),
        location: "Sintra",
        terrain: .outdoor,
        wallAngle: .slab,
        holds: [.crimps],
        styles: [.footwork, .reachy],
        voiceNote: "sample.m4a",
        photos: ["cool_slab"],
        video: "sintra_boulder_1"
    )
    let sample2 = Route(
        name: "Easy Pink Flash",
        grade: Grade(baseScore: 500),
        location: "Wroclaw",
        terrain: .indoor,
        wallAngle: .vertical,
        holds: [.jugs],
        styles: [],
        photos: ["easy_pink_flash"],
        isProject: true
    )
    container.mainContext.insert(sample1)
    container.mainContext.insert(sample2)

    return MainTabView()
        .modelContainer(container)
        .preferredColorScheme(.dark)
}

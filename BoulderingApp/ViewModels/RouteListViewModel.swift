//
//  RouteListViewModel.swift
//  BoulderingApp
//
//  Created by Przemyslaw Idziak on 15/11/2026.
//

import Foundation
import SwiftData

enum RouteQuickFilter: String, CaseIterable, Identifiable {
    case all = "All"
    case indoor = "Indoor"
    case outdoor = "Outdoor"
    case projects = "Projects"

    var id: String { rawValue }
}

@Observable
@MainActor
final class RouteListViewModel {
    var routes: [Route] = []
    var searchText = ""
    var selectedFilter: RouteQuickFilter = .all
    var errorMessage: String?

    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        fetchRoutes()
    }

    func fetchRoutes() {
        let descriptor = FetchDescriptor<Route>(sortBy: [SortDescriptor(\.date, order: .reverse)])
        do {
            routes = try modelContext.fetch(descriptor)
        } catch {
            errorMessage = "Failed to load routes: \(error.localizedDescription)"
        }
    }

    var filteredRoutes: [Route] {
        routes.filter { route in
            let matchesFilter = switch selectedFilter {
            case .all: true
            case .indoor: route.terrain == .indoor
            case .outdoor: route.terrain == .outdoor
            case .projects: route.isProject
            }
            let matchesSearch = searchText.isEmpty || route.name.localizedCaseInsensitiveContains(searchText) || route.location.localizedCaseInsensitiveContains(searchText)
            return matchesSearch && matchesFilter
        }
    }
}

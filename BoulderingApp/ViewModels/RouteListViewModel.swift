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
    static let defaultMinGradeScore = Grade.allGrades.first?.score ?? 400
    static let defaultMaxGradeScore = Grade.allGrades.last?.score ?? 833

    var routes: [Route] = []
    var searchText = ""
    var selectedFilter: RouteQuickFilter = .all
    var minGradeScore: Int = defaultMinGradeScore
    var maxGradeScore: Int = defaultMaxGradeScore
    var selectedWallAngles: Set<WallAngle> = []
    var selectedHolds: Set<HoldType> = []
    var selectedStyles: Set<RouteStyle> = []
    var errorMessage: String?

    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        fetchRoutes()
    }

    var isGradeFilterActive: Bool {
        minGradeScore != Self.defaultMinGradeScore || maxGradeScore != Self.defaultMaxGradeScore
    }

    var hasActiveFilters: Bool {
        isGradeFilterActive || !selectedWallAngles.isEmpty || !selectedHolds.isEmpty || !selectedStyles.isEmpty
    }

    func fetchRoutes() {
        let descriptor = FetchDescriptor<Route>(sortBy: [SortDescriptor(\.date, order: .reverse)])
        do {
            routes = try modelContext.fetch(descriptor)
        } catch {
            errorMessage = "Failed to load routes: \(error.localizedDescription)"
        }
    }

    func toggleWallAngle(_ angle: WallAngle) {
        if selectedWallAngles.contains(angle) {
            selectedWallAngles.remove(angle)
        } else {
            selectedWallAngles.insert(angle)
        }
    }

    func toggleHold(_ hold: HoldType) {
        if selectedHolds.contains(hold) {
            selectedHolds.remove(hold)
        } else {
            selectedHolds.insert(hold)
        }
    }

    func toggleStyle(_ style: RouteStyle) {
        if selectedStyles.contains(style) {
            selectedStyles.remove(style)
        } else {
            selectedStyles.insert(style)
        }
    }

    func clearFilters() {
        minGradeScore = Self.defaultMinGradeScore
        maxGradeScore = Self.defaultMaxGradeScore
        selectedWallAngles = []
        selectedHolds = []
        selectedStyles = []
    }

    var filteredRoutes: [Route] {
        routes.filter { route in
            let matchesQuickFilter = switch selectedFilter {
                case .all: true
                case .indoor: route.terrain == .indoor
                case .outdoor: route.terrain == .outdoor
                case .projects: route.isProject
            }
            let matchesSearch = searchText.isEmpty || route.name.localizedCaseInsensitiveContains(searchText) || route.location.localizedCaseInsensitiveContains(searchText)
            let matchesGrade = !isGradeFilterActive || (route.grade.baseScore >= minGradeScore && route.grade.baseScore <= maxGradeScore)
            let matchesWallAngle = selectedWallAngles.isEmpty || (route.wallAngle.map { selectedWallAngles.contains($0) } ?? false)
            let matchesHolds = selectedHolds.isEmpty || !route.holds.isDisjoint(with: selectedHolds) //match routes with any selected hold
            let matchesStyles = selectedStyles.isEmpty || !route.styles.isDisjoint(with: selectedStyles) //match routes with any selected style
            return matchesQuickFilter && matchesSearch && matchesGrade && matchesWallAngle && matchesHolds && matchesStyles
        }
    }
}

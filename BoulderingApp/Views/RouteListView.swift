//
//  RouteListView.swift
//  BoulderingApp
//
//  Created by Przemyslaw Idziak on 09/11/2026.
//

import SwiftData
import SwiftUI

struct RouteListView: View {
    @State private var viewModel: RouteListViewModel
    @State private var showingFilters = false

    init(modelContext: ModelContext) {
        _viewModel = State(initialValue: RouteListViewModel(modelContext: modelContext))
    }

    private var showClearButton: Bool {
        viewModel.hasActiveFilters || viewModel.selectedFilter != .all
    }

    var body: some View {
        VStack(spacing: 14) {
            searchBar
                .padding(.horizontal)

            filterBar

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(.red)
                    .padding(.horizontal)
            }

            routeContent
        }
        .padding(.top, 8)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color.appBackground.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar) //to hide the system navigation bar
        .navigationDestination(for: Route.self) { route in
            DetailsView(route: route)
                .toolbar(.hidden, for: .tabBar)
        }
        .sheet(isPresented: $showingFilters) {
            RouteFiltersView(viewModel: viewModel)
                .presentationDetents([.fraction(0.65), .large])
                .presentationDragIndicator(.visible)
                .presentationBackground(Color.appBackground)
        }
        .onAppear {
            viewModel.fetchRoutes()
        }
    }

    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.black)

            TextField("", text: $viewModel.searchText, prompt: Text("Search").foregroundStyle(.black.opacity(0.75)))
                .foregroundStyle(.black)
                .autocorrectionDisabled()

            if !viewModel.searchText.isEmpty {
                Button {
                    viewModel.searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.black.opacity(0.65))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(Capsule().fill(Color.appCard))
    }

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                if showClearButton {
                    Button {
                        withAnimation(.snappy(duration: 0.2)) {
                            viewModel.clearAllFilters()
                        }
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title3)
                            .foregroundStyle(.white)
                    }
                    .buttonStyle(.plain)
                    .transition(.scale.combined(with: .opacity))//clean appearing
                }

                ForEach(RouteQuickFilter.allCases) { filter in
                    let isSelected = viewModel.selectedFilter == filter
                    Button {
                        withAnimation(.snappy(duration: 0.15)) {
                            viewModel.selectedFilter = filter
                        }
                    } label: {
                        Text(filter.rawValue)
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundStyle(isSelected ? .black : .white)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 7)
                            .background(Capsule().fill(isSelected ? Color.appGreen : Color.appCard))
                    }
                    .buttonStyle(.plain)
                }

                filtersSheetButton
            }
            .padding(.horizontal)
            .padding(.vertical, 6) //extra vertical space so the top-right badge is not clipped
        }
    }

    private var filtersSheetButton: some View {
        Button {
            showingFilters = true
        } label: {
            HStack(spacing: 5) {
                Text("Filters")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                Image(systemName: "line.3.horizontal.decrease.circle.fill")
                    .font(.subheadline)
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 14)
            .padding(.vertical, 7)
            .background(Capsule().fill(viewModel.hasActiveFilters ? Color.white.opacity(0.55) : Color.appCard))
            .overlay(alignment: .topTrailing) {
                if viewModel.activeFilterCount > 0 {
                    Text("\(viewModel.activeFilterCount)")
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundStyle(.black)
                        .frame(minWidth: 18, minHeight: 18)
                        .background(Circle().fill(Color.appGreen))
                        .offset(x: 5, y: -6)
                }
            }
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder //ViewBuilder because we have either VStack or ScrollView
    private var routeContent: some View {
        if viewModel.routes.isEmpty {
            VStack(spacing: 10) {
                Image(systemName: "figure.climbing")
                    .font(.largeTitle)
                    .foregroundStyle(.secondary)
                Text("No routes yet")
                    .font(.headline)
                    .foregroundStyle(.white)
                Text("Log your first boulder in the Add Route tab.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if viewModel.filteredRoutes.isEmpty {
            VStack(spacing: 12) {
                Image(systemName: "line.3.horizontal.decrease.circle")
                    .font(.largeTitle)
                    .foregroundStyle(.secondary)
                Text("No matching routes")
                    .font(.headline)
                    .foregroundStyle(.white)
                Button {
                    withAnimation(.snappy(duration: 0.2)) {
                        viewModel.searchText = ""
                        viewModel.clearAllFilters()
                    }
                } label: {
                    Text("Reset filters")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.black)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(Color.appGreen))
                }
                .buttonStyle(.plain)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            ScrollView {
                LazyVStack(spacing: 16) {
                    ForEach(viewModel.filteredRoutes) { route in
                        NavigationLink(value: route) {
                            RouteCardView(route: route, coverImage: viewModel.coverImage(for: route))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 20)
            }
        }
    }
}

private struct RouteCardView: View {
    let route: Route
    let coverImage: UIImage?

    private var previewTags: [String] {
        let sortedHolds = route.holds.map { $0.rawValue }.sorted()
        let sortedStyles = route.styles.map { $0.rawValue }.sorted()
        var tags: [String] = []

        if let angle = route.wallAngle { tags.append(angle.rawValue) }
        if let firstHold = sortedHolds.first { tags.append(firstHold) }
        if let firstStyle = sortedStyles.first { tags.append(firstStyle) }

        tags.append(contentsOf: sortedHolds.dropFirst())
        tags.append(contentsOf: sortedStyles.dropFirst())

        if tags.isEmpty, let terrain = route.terrain { tags.append(terrain.rawValue) }

        return tags
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(route.name)
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                    .lineLimit(1)

                Spacer()

                Text(route.grade.formatted())
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundStyle(gradeTextColor)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(gradeBadgeColor))
            }

            if let coverImage {
                Image(uiImage: coverImage)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity)
                    .frame(height: 280)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            } else {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.appBackground)
                    .frame(maxWidth: .infinity)
                    .frame(height: 180)
                    .overlay {
                        Image(systemName: "photo")
                            .font(.largeTitle)
                            .foregroundStyle(.secondary)
                    }
            }

            HStack(spacing: 8) {
                if !previewTags.isEmpty {
                    ViewThatFits(in: .horizontal) {
                        tagRow(visibleCount: previewTags.count)
                        tagRow(visibleCount: min(4, previewTags.count))
                        tagRow(visibleCount: min(3, previewTags.count))
                        tagRow(visibleCount: min(2, previewTags.count))
                        tagRow(visibleCount: 1)
                    }
                }

                Spacer(minLength: 4)

                if route.voiceNote != nil {
                    Image(systemName: "mic.fill")
                        .foregroundStyle(.white)
                }

                if route.video != nil {
                    Image(systemName: "video.fill")
                        .foregroundStyle(.white)
                }
            }
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color.appCard))
    }

    private func tagRow(visibleCount: Int) -> some View {
        let shownTags = previewTags.prefix(visibleCount)
        let remainingCount = previewTags.count - shownTags.count

        return HStack(spacing: 8) {
            ForEach(Array(shownTags), id: \.self) { tag in
                tagPill(tag)
            }
            if remainingCount > 0 {
                tagPill("+\(remainingCount)")
            }
        }
    }

    private func tagPill(_ text: String) -> some View {
        Text(text)
            .font(.footnote)
            .fontWeight(.semibold)
            .foregroundStyle(.white)
            .lineLimit(1)
            .fixedSize(horizontal: true, vertical: false) //prevent pills from truncating before ViewThatFits drops a tag
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Capsule().fill(Color.appBackground.opacity(0.65)))
    }

    private var gradeBadgeColor: Color {
        switch route.grade.baseScore {
        case ..<500: .appGreen
        case 500..<600: .yellow
        case 600..<700: .red
        case 700..<800: .purple
        default: .black
        }
    }

    private var gradeTextColor: Color {
        route.grade.baseScore < 600 ? .black : .white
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

    return NavigationStack {
        RouteListView(modelContext: container.mainContext)
    }
    .modelContainer(container) //keeps container alive for the lifetime of the preview
    .preferredColorScheme(.dark)
}

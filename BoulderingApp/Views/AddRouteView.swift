//
//  AddRouteView.swift
//  BoulderingApp
//
//  Created by Przemyslaw Idziak on 27/12/2026.
//

import SwiftData
import SwiftUI

struct AddRouteView: View {
    @State private var viewModel: AddRouteViewModel
    @State private var showingCharacteristics = false

    var gradeScale: GradeScale = .font
    var onSaved: () -> Void = {}

    init(modelContext: ModelContext, gradeScale: GradeScale = .font, onSaved: @escaping () -> Void = {}) {
        _viewModel = State(initialValue: AddRouteViewModel(modelContext: modelContext))
        self.gradeScale = gradeScale
        self.onSaved = onSaved
    }

    private var selectedCharacteristics: [String] {
        var tags: [String] = []
        if let terrain = viewModel.terrain { tags.append(terrain.rawValue) }
        if let wallAngle = viewModel.wallAngle { tags.append(wallAngle.rawValue) }
        tags.append(contentsOf: viewModel.holds.map { $0.rawValue }.sorted())
        tags.append(contentsOf: viewModel.styles.map { $0.rawValue }.sorted())
        return tags
    }

    var body: some View {
        VStack(spacing: 0) {
            header
                .padding(.horizontal)
                .padding(.top, 8)
                .padding(.bottom, 12)

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(.red)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                    .padding(.bottom, 8)
            }

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    mediaSection
                    nameSection
                    gradeSection
                    characteristicsSection
                    projectSection
                    locationSection
                    notesSection
                    shoeSection
                }
                .padding(.horizontal)
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color.appBackground.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showingCharacteristics) {
            CharacteristicsPickerView(
                terrain: $viewModel.terrain,
                wallAngle: $viewModel.wallAngle,
                holds: $viewModel.holds,
                styles: $viewModel.styles
            )
            .presentationDetents([.fraction(0.65), .large])
            .presentationDragIndicator(.visible)
            .presentationBackground(Color.appBackground)
        }
        .onAppear {
            viewModel.fetchAvailableShoes()
        }
        .task {
            await viewModel.loadDefaultLocation()
        }
    }

    private var header: some View {
        HStack {
            Button("Cancel") {
                withAnimation(.snappy(duration: 0.2)) {
                    viewModel.resetForm()
                }
            }
            .font(.title3)
            .foregroundStyle(.white)

            Spacer()

            Button {
                Task {
                    if await viewModel.saveRoute() {
                        onSaved()
                    }
                }
            } label: {
                Group {
                    if viewModel.isSaving {
                        ProgressView()
                            .tint(.black)
                    } else {
                        Text("Save")
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundStyle(.black)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 8)
                .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color.appGreen))
                .opacity(viewModel.canSave && !viewModel.isSaving ? 1 : 0.4)
            }
            .buttonStyle(.plain)
            .disabled(!viewModel.canSave || viewModel.isSaving)
        }
    }

    private var mediaSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionLabel("Media")

            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.appCard)
                .frame(maxWidth: .infinity)
                .frame(height: 140)
                .overlay {
                    Image(systemName: "plus")
                        .font(.system(size: 40, weight: .bold))
                        .foregroundStyle(.white)
                }
        }
    }

    private var nameSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionLabel("Route Name")

            TextField("", text: $viewModel.name, prompt: Text("Enter route name").foregroundStyle(.white.opacity(0.5)))
                .foregroundStyle(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.appCard))
        }
    }

    private var gradeSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionLabel("Grade")

            NavigationLink {
                SelectGradeView(selectedGrade: $viewModel.selectedGrade, gradeScale: gradeScale)
                    .toolbar(.hidden, for: .tabBar)
            } label: {
                HStack {
                    Text(viewModel.selectedGrade?.formatted(in: gradeScale) ?? "Select Grade")
                        .foregroundStyle(viewModel.selectedGrade == nil ? .white.opacity(0.5) : .white)
                        .fontWeight(viewModel.selectedGrade == nil ? .regular : .semibold)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.6))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.appCard))
            }
            .buttonStyle(.plain)
        }
    }

    private var characteristicsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            if selectedCharacteristics.isEmpty {
                sectionLabel("Characteristics")

                Button {
                    showingCharacteristics = true
                } label: {
                    HStack {
                        Text("Select Characteristics")
                            .foregroundStyle(.white.opacity(0.5))
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.footnote)
                            .foregroundStyle(.white.opacity(0.6))
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.appCard))
                }
                .buttonStyle(.plain)
            } else {
                HStack {
                    sectionLabel("Characteristics")
                    Spacer()
                    Button {
                        showingCharacteristics = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundStyle(.white)
                            .padding(8)
                            .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color.appCard))
                    }
                    .buttonStyle(.plain)
                }

                FlowLayout(spacing: 8) {
                    ForEach(selectedCharacteristics, id: \.self) { tag in
                        Text(tag)
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundStyle(.white)
                            .lineLimit(1)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Capsule().fill(Color.appCard))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle()) //make the whole chip area tappable to edit
                .onTapGesture {
                    showingCharacteristics = true
                }
            }
        }
    }

    private var projectSection: some View {
        Toggle(isOn: $viewModel.isProject) {
            Text("Project")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.white)
        }
        .tint(.appGreen)
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.appCard))
    }

    private var locationSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionLabel("Location")

            HStack(spacing: 10) {
                TextField("", text: $viewModel.location, prompt: Text("Enter location").foregroundStyle(.white.opacity(0.5)))
                    .foregroundStyle(.white)

                if viewModel.isFetchingLocation {
                    ProgressView()
                        .tint(.appGreen)
                } else {
                    Button {
                        viewModel.location = ""
                        Task { await viewModel.loadDefaultLocation() }
                    } label: {
                        Image(systemName: "location.fill")
                            .font(.subheadline)
                            .foregroundStyle(.appGreen)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.appCard))
        }
    }

    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionLabel("Notes")

            TextField("", text: $viewModel.betaBreakdown, prompt: Text("Add notes...").foregroundStyle(.white.opacity(0.5)), axis: .vertical)
                .foregroundStyle(.white)
                .lineLimit(4...8)
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.appCard))
        }
    }

    private var shoeSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionLabel("Shoe")

            if viewModel.availableShoes.isEmpty {
                Text("No active shoes")
                    .foregroundStyle(.white.opacity(0.5))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.appCard))
            } else {
                Menu {
                    Button {
                        viewModel.selectedShoe = nil
                    } label: {
                        if viewModel.selectedShoe == nil {
                            Label("None", systemImage: "checkmark")
                        } else {
                            Text("None")
                        }
                    }

                    ForEach(viewModel.availableShoes) { shoe in
                        Button {
                            viewModel.selectedShoe = shoe
                        } label: {
                            let label = "\(shoe.name) (\(shoe.condition.rawValue))"
                            if viewModel.selectedShoe?.id == shoe.id {
                                Label(label, systemImage: "checkmark")
                            } else {
                                Text(label)
                            }
                        }
                    }
                } label: {
                    HStack {
                        Text(viewModel.selectedShoe?.name ?? "Select shoe")
                            .foregroundStyle(viewModel.selectedShoe == nil ? .white.opacity(0.5) : .white)
                        Spacer()
                        Image(systemName: "chevron.up.chevron.down")
                            .font(.footnote)
                            .foregroundStyle(.white.opacity(0.6))
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.appCard))
                }
            }
        }
    }

    private func sectionLabel(_ title: String) -> some View {
        Text(title)
            .font(.subheadline)
            .foregroundStyle(.white)
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Route.self, Shoe.self, configurations: config)
    let sampleShoe = Shoe(name: "La Sportiva Skwama", condition: .good)
    container.mainContext.insert(sampleShoe)

    return NavigationStack {
        AddRouteView(modelContext: container.mainContext)
    }
    .modelContainer(container) //keeps container alive for the lifetime of the preview
    .preferredColorScheme(.dark)
}

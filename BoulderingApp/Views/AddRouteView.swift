//
//  AddRouteView.swift
//  BoulderingApp
//
//  Created by Przemyslaw Idziak on 27/12/2026.
//

import AVFoundation
import PhotosUI
import SwiftData
import SwiftUI
import UniformTypeIdentifiers

private nonisolated struct PickedVideo: Transferable, Sendable {
    let url: URL

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(contentType: .movie) { video in
            SentTransferredFile(video.url)
        } importing: { received in
            let ext = received.file.pathExtension.isEmpty ? "mov" : received.file.pathExtension
            let tempURL = FileManager.default.temporaryDirectory.appending(path: "\(UUID().uuidString).\(ext)")
            try FileManager.default.copyItem(at: received.file, to: tempURL) //received.file is deleted once importing returns
            return Self(url: tempURL)
        }
    }
}

struct AddRouteView: View {
    @State private var viewModel: AddRouteViewModel
    @State private var showingCharacteristics = false
    @State private var selectedMediaItems: [PhotosPickerItem] = []
    @State private var videoThumbnail: UIImage?
    @State private var isLoadingMedia = false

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
        .onChange(of: selectedMediaItems) { _, newItems in
            guard !newItems.isEmpty else { return }
            Task { await handlePickedMedia(newItems) }
        }
    }

    private var header: some View {
        HStack {
            Button("Cancel") {
                withAnimation(.snappy(duration: 0.2)) {
                    viewModel.resetForm()
                    videoThumbnail = nil
                }
            }
            .font(.title3)
            .foregroundStyle(.white)

            Spacer()

            Button {
                Task {
                    if await viewModel.saveRoute() {
                        videoThumbnail = nil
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

    private var hasSelectedMedia: Bool {
        !viewModel.pendingPhotoData.isEmpty || viewModel.pendingVideoURL != nil
    }

    private var mediaSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                sectionLabel("Media")
                Spacer()
                if isLoadingMedia {
                    ProgressView()
                        .tint(.appGreen)
                }
            }

            if !hasSelectedMedia {
                PhotosPicker(selection: $selectedMediaItems, maxSelectionCount: 10, matching: .any(of: [.images, .videos])) {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color.appCard)
                        .frame(maxWidth: .infinity)
                        .frame(height: 140)
                        .overlay {
                            VStack(spacing: 8) {
                                Image(systemName: "plus")
                                    .font(.system(size: 40, weight: .bold))
                                    .foregroundStyle(.white)
                                Text("Add photos or video")
                                    .font(.caption)
                                    .foregroundStyle(.white.opacity(0.65))
                            }
                        }
                }
                .buttonStyle(.plain)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(Array(viewModel.pendingPhotoData.enumerated()), id: \.offset) { index, data in
                            if let image = UIImage(data: data) {
                                mediaThumbnail(image: image, isVideo: false) {
                                    withAnimation(.snappy(duration: 0.2)) {
                                        viewModel.removePhoto(at: index)
                                    }
                                }
                            }
                        }

                        if viewModel.pendingVideoURL != nil {
                            mediaThumbnail(image: videoThumbnail, isVideo: true) {
                                withAnimation(.snappy(duration: 0.2)) {
                                    viewModel.removePendingVideo()
                                    videoThumbnail = nil
                                }
                            }
                        }

                        PhotosPicker(selection: $selectedMediaItems, maxSelectionCount: 10, matching: .any(of: [.images, .videos])) {
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(Color.appCard)
                                .frame(width: 100, height: 100)
                                .overlay {
                                    Image(systemName: "plus")
                                        .font(.title2.bold())
                                        .foregroundStyle(.white)
                                }
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.vertical, 2)
                }
            }
        }
    }

    private func mediaThumbnail(image: UIImage?, isVideo: Bool, onRemove: @escaping () -> Void) -> some View {
        ZStack(alignment: .topTrailing) {
            Group {
                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                } else {
                    Color.appCard
                        .overlay {
                            Image(systemName: isVideo ? "video.fill" : "photo")
                                .font(.title2)
                                .foregroundStyle(.white.opacity(0.7))
                        }
                }
            }
            .frame(width: 100, height: 100)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(alignment: .bottomLeading) {
                if isVideo {
                    Image(systemName: "video.fill")
                        .font(.caption)
                        .foregroundStyle(.white)
                        .padding(6)
                        .background(Circle().fill(.black.opacity(0.65)))
                        .padding(6)
                }
            }

            Button(action: onRemove) {
                Image(systemName: "xmark.circle.fill")
                    .font(.title3)
                    .foregroundStyle(.white, .black.opacity(0.75))
            }
            .buttonStyle(.plain)
            .padding(4)
        }
    }

    private func handlePickedMedia(_ items: [PhotosPickerItem]) async {
        isLoadingMedia = true
        defer {
            selectedMediaItems = []
            isLoadingMedia = false
        }

        for item in items {
            let isVideo = item.supportedContentTypes.contains { $0.conforms(to: .movie) || $0.conforms(to: .video) }
            if isVideo {
                if let pickedVideo = try? await item.loadTransferable(type: PickedVideo.self) {
                    viewModel.setPendingVideo(url: pickedVideo.url)
                    videoThumbnail = await generateVideoThumbnail(from: pickedVideo.url)
                } else {
                    viewModel.errorMessage = "Couldn't load selected video."
                }
            } else {
                if let rawData = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: rawData) {
                    let jpegData = image.jpegData(compressionQuality: 0.85) ?? rawData
                    viewModel.pendingPhotoData.append(jpegData)
                } else {
                    viewModel.errorMessage = "Couldn't load selected photo."
                }
            }
        }
    }

    private func generateVideoThumbnail(from url: URL) async -> UIImage? {
        let asset = AVURLAsset(url: url)
        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true //keep portrait orientation for iPhone videos
        guard let cgImage = try? await generator.image(at: .zero).image else { return nil }
        return UIImage(cgImage: cgImage)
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

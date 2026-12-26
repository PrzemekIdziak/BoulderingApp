//
//  RouteFiltersView.swift
//  BoulderingApp
//
//  Created by Przemyslaw Idziak on 25/12/2026.
//

import SwiftData
import SwiftUI

struct RouteFiltersView: View {
    @Bindable var viewModel: RouteListViewModel
    var gradeScale: GradeScale = .font
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            header
                .padding(.horizontal)
                .padding(.top, 20)
                .padding(.bottom, 16)

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    gradeSection
                    wallAngleSection
                    holdTypeSection
                    styleSection
                }
                .padding(.horizontal)
                .padding(.bottom, 24)
            }

            applyButton
                .padding(.horizontal)
                .padding(.vertical, 12)
        }
        .background(Color.appBackground.ignoresSafeArea())
    }

    private var header: some View {
        HStack {
            Text("Filters")
                .font(.title2)
                .bold()
                .foregroundStyle(.white)
            Spacer()
            Button {
                withAnimation(.snappy(duration: 0.2)) {//smooth toggle
                    viewModel.clearFilters()
                }
            } label: {
                Text("Clear")
                    .foregroundStyle(.white)
                    .underline()
            }
        }
    }

    private var gradeSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Grade:")
                .font(.subheadline)
                .foregroundStyle(.white)
            GradeRangeSlider(minScore: $viewModel.minGradeScore, maxScore: $viewModel.maxGradeScore, scale: gradeScale)
        }
    }

    private var wallAngleSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Wall Angle:")
                .font(.subheadline)
                .foregroundStyle(.white)
            FlowLayout(spacing: 8) {
                ForEach(WallAngle.allCases, id: \.self) { angle in
                    filterChip(title: angle.rawValue, isSelected: viewModel.selectedWallAngles.contains(angle)) {
                        viewModel.toggleWallAngle(angle)
                    }
                }
            }
        }
    }

    private var holdTypeSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Hold Type:")
                .font(.subheadline)
                .foregroundStyle(.white)
            FlowLayout(spacing: 8) {
                ForEach(HoldType.allCases) { hold in
                    filterChip(title: hold.rawValue, isSelected: viewModel.selectedHolds.contains(hold)) {
                        viewModel.toggleHold(hold)
                    }
                }
            }
        }
    }

    private var styleSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Style:")
                .font(.subheadline)
                .foregroundStyle(.white)
            FlowLayout(spacing: 8) {
                ForEach(RouteStyle.allCases) { style in
                    filterChip(title: style.rawValue, isSelected: viewModel.selectedStyles.contains(style)) {
                        viewModel.toggleStyle(style)
                    }
                }
            }
        }
    }

    private var applyButton: some View {
        Button {
            dismiss()
        } label: {
            Text("Apply")
                .font(.headline)
                .fontWeight(.bold)
                .foregroundStyle(.black)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.appGreen))
        }
    }

    private func filterChip(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button {
            withAnimation(.snappy(duration: 0.15)) {
                action()
            }
        } label: {
            Text(title)
                .font(.subheadline)
                .fontWeight(.semibold)
                .lineLimit(1)
                .foregroundStyle(isSelected ? .black : .white)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(isSelected ? Color.appGreen : Color.appCard))
        }
        .buttonStyle(.plain)
    }
}

private struct GradeRangeSlider: View {
    @Binding var minScore: Int
    @Binding var maxScore: Int
    var scale: GradeScale

    private let grades = Grade.allGrades
    private let thumbSize: CGFloat = 24
    private let trackHeight: CGFloat = 6

    private var maxStep: Int {
        max(grades.count - 1, 1)
    }

    private var minIndex: Int {
        grades.firstIndex(where: { $0.score == minScore }) ?? 0
    }

    private var maxIndex: Int {
        grades.firstIndex(where: { $0.score == maxScore }) ?? maxStep
    }

    var body: some View {
        HStack(spacing: 12) {
            Text(Grade(baseScore: minScore).formatted(in: scale))
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.white)
                .frame(minWidth: 36, alignment: .leading)

            GeometryReader { geometry in
                let trackWidth = max(geometry.size.width - thumbSize, 1)
                let minX = CGFloat(minIndex) / CGFloat(maxStep) * trackWidth
                let maxX = CGFloat(maxIndex) / CGFloat(maxStep) * trackWidth

                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.appCard)
                        .frame(height: trackHeight)
                        .padding(.horizontal, thumbSize / 2)

                    Capsule()
                        .fill(Color.appGreen)
                        .frame(width: max(maxX - minX, 0), height: trackHeight)
                        .offset(x: minX + thumbSize / 2)

                    Circle()
                        .fill(.white)
                        .frame(width: thumbSize, height: thumbSize)
                        .offset(x: minX)
                        .gesture(
                            DragGesture(coordinateSpace: .named("gradeSlider")).onChanged { value in
                                let rawIndex = Int(((value.location.x - thumbSize / 2) / trackWidth * CGFloat(maxStep)).rounded())
                                let clamped = min(max(0, rawIndex), maxIndex) //keep lower thumb at or below upper thumb
                                minScore = grades[clamped].score
                            }
                        )

                    Circle()
                        .fill(.white)
                        .frame(width: thumbSize, height: thumbSize)
                        .offset(x: maxX)
                        .gesture(
                            DragGesture(coordinateSpace: .named("gradeSlider")).onChanged { value in
                                let rawIndex = Int(((value.location.x - thumbSize / 2) / trackWidth * CGFloat(maxStep)).rounded())
                                let clamped = min(max(minIndex, rawIndex), maxStep) //keep upper thumb at or above lower thumb
                                maxScore = grades[clamped].score
                            }
                        )
                }
                .frame(maxHeight: .infinity)
                .coordinateSpace(.named("gradeSlider"))
            }
            .frame(height: thumbSize)

            Text(Grade(baseScore: maxScore).formatted(in: scale))
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.white)
                .frame(minWidth: 36, alignment: .trailing)
        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Route.self, Shoe.self, configurations: config)
    let vm = RouteListViewModel(modelContext: container.mainContext)
    RouteFiltersView(viewModel: vm)
        .modelContainer(container) //keeps container alive for the lifetime of the preview
        .preferredColorScheme(.dark)
}

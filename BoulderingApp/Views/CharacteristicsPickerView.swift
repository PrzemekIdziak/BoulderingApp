//
//  CharacteristicsPickerView.swift
//  BoulderingApp
//
//  Created by Przemyslaw Idziak on 27/12/2026.
//

import SwiftUI

struct CharacteristicsPickerView: View {
    @Binding var terrain: Terrain?
    @Binding var wallAngle: WallAngle?
    @Binding var holds: Set<HoldType>
    @Binding var styles: Set<RouteStyle>

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            header
                .padding(.horizontal)
                .padding(.top, 20)
                .padding(.bottom, 16)

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    terrainSection
                    wallAngleSection
                    holdTypeSection
                    styleSection
                }
                .frame(maxWidth: .infinity, alignment: .leading) //prevent ScrollView from centering narrower FlowLayout rows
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
            Text("Characteristics")
                .font(.title2)
                .bold()
                .foregroundStyle(.white)
            Spacer()
            Button {
                withAnimation(.snappy(duration: 0.2)) {
                    clearAll()
                }
            } label: {
                Text("Clear")
                    .foregroundStyle(.white)
                    .underline()
            }
        }
    }

    private var terrainSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Terrain:")
                .font(.subheadline)
                .foregroundStyle(.white)
            FlowLayout(spacing: 8) {
                ForEach(Terrain.allCases, id: \.self) { option in
                    chip(title: option.rawValue, isSelected: terrain == option) {
                        terrain = (terrain == option) ? nil : option //single-select toggle
                    }
                }
            }
        }
    }

    private var wallAngleSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Wall Angle:")
                .font(.subheadline)
                .foregroundStyle(.white)
            FlowLayout(spacing: 8) {
                ForEach(WallAngle.allCases, id: \.self) { angle in
                    chip(title: angle.rawValue, isSelected: wallAngle == angle) {
                        wallAngle = (wallAngle == angle) ? nil : angle //single-select toggle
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
                    chip(title: hold.rawValue, isSelected: holds.contains(hold)) {
                        toggle(hold, in: &holds)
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
                    chip(title: style.rawValue, isSelected: styles.contains(style)) {
                        toggle(style, in: &styles)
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

    private func chip(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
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

    private func toggle<T: Hashable>(_ element: T, in set: inout Set<T>) {
        if set.contains(element) { set.remove(element) } else { set.insert(element) }
    }

    private func clearAll() {
        terrain = nil
        wallAngle = nil
        holds = []
        styles = []
    }
}

#Preview {
    @Previewable @State var terrain: Terrain? = .outdoor
    @Previewable @State var wallAngle: WallAngle? = .overhang
    @Previewable @State var holds: Set<HoldType> = [.dualTexture]
    @Previewable @State var styles: Set<RouteStyle> = [.mantle]

    CharacteristicsPickerView(terrain: $terrain, wallAngle: $wallAngle, holds: $holds, styles: $styles)
        .preferredColorScheme(.dark)
}

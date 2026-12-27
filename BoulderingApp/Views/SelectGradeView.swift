//
//  SelectGradeView.swift
//  BoulderingApp
//
//  Created by Przemyslaw Idziak on 27/12/2026.
//

import SwiftUI

struct SelectGradeView: View {
    @Binding var selectedGrade: Grade?
    var gradeScale: GradeScale = .font

    @Environment(\.dismiss) private var dismiss

    private let grades = Grade.allGrades.map { Grade(baseScore: $0.score) }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 10) {
                ForEach(grades) { grade in
                    let isSelected = selectedGrade == grade
                    Button {
                        selectedGrade = grade
                        dismiss()
                    } label: {
                        HStack {
                            Text(grade.formatted(in: gradeScale))
                                .font(.body)
                                .fontWeight(.semibold)
                            Spacer()
                            if isSelected {
                                Image(systemName: "checkmark")
                                    .font(.body)
                                    .fontWeight(.bold)
                            }
                        }
                        .foregroundStyle(isSelected ? .black : .white)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 16)
                        .frame(maxWidth: .infinity)
                        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(isSelected ? Color.appGreen : Color.appCard))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 12)
        }
        .background(Color.appBackground.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Select Grade")
                    .font(.title2)
                    .foregroundStyle(.white)
                    .bold()
            }
        }
        .tint(Color.appGreen)
    }
}

#Preview {
    @Previewable @State var selectedGrade: Grade? = Grade(baseScore: 650)
    NavigationStack {
        SelectGradeView(selectedGrade: $selectedGrade)
    }
    .preferredColorScheme(.dark)
}

//
//  Grade.swift
//  BoulderingApp
//
//  Created by Przemyslaw Idziak on 08/11/2026.
//

import Foundation

enum GradeScale: String, CaseIterable, Codable {
    case font = "Fontainebleau"
    case vScale = "V-Scale"
}

struct Grade: Comparable, Hashable, Codable, Identifiable {
    var baseScore: Int
    var id: Int { baseScore }
    
    static func < (lhs: Grade, rhs: Grade) -> Bool {
        return lhs.baseScore < rhs.baseScore
    }
    
    static let allGrades: [(score: Int, font: String, vScale: String)] = [
        (400, "4a", "V0"),  (433, "4b", "V0+"), (467, "4c", "V1"),
        (500, "5a", "V1+"), (533, "5b", "V2"),  (567, "5c", "V2+"),
        (600, "6a", "V3"),  (617, "6a+", "V3+"),(633, "6b", "V4"),
        (650, "6b+", "V4+"),(667, "6c", "V5"),  (683, "6c+", "V5+"),
        (700, "7a", "V6"),  (717, "7a+", "V7"),  (733, "7b", "V8"),
        (750, "7b+", "V8+"),(767, "7c", "V9"),  (783, "7c+", "V10"),
        (800, "8a", "V11"), (817, "8a+", "V12"), (833, "8b", "V13")
    ]
    
    func formatted(in scale: GradeScale = .font) -> String {
        guard let match = Self.allGrades.first(where: { $0.score == baseScore }) else {
            return "\(baseScore)"
        }
        return scale == .font ? match.font : match.vScale
    }
}

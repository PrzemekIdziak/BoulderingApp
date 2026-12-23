//
//  Shoe.swift
//  BoulderingApp
//
//  Created by Przemyslaw Idziak on 30/11/2026.
//

import Foundation
import SwiftData

enum ShoeCondition: String, CaseIterable, Codable, Identifiable {
    case brandNew = "New"
    case good = "Good"
    case worn = "Worn"
    case needsResole = "Needs resole"
    case resoled =  "Resoled"
    
    var id: String {rawValue}
}

@Model
final class Shoe {
    var name: String
    var condition: ShoeCondition
    var notes: String?
    var isRetired: Bool
    var addedDate: Date
    
    @Relationship(deleteRule: .nullify, inverse: \Route.shoe)
    var routes: [Route] = []
    
    init(
        name: String,
        condition: ShoeCondition = .brandNew,
        notes: String? = nil,
        isRetired: Bool = false,
        addedDate: Date = .now
    ) {
        self.name = name
        self.condition = condition
        self.notes = notes
        self.isRetired = isRetired
        self.addedDate = addedDate
    }
}

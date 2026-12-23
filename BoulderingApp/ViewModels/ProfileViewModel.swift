//
//  ProfileViewModel.swift
//  BoulderingApp
//
//  Created by Przemyslaw Idziak on 30/11/2026.
//
import Foundation

@Observable
@MainActor
final class ProfileViewModel {
    var name: String
    var homeGym: String
    var shoes: String
    var preferredScale: GradeScale
    
    init(name: String, homeGym: String, shoes: String, preferredScale: GradeScale) {
        self.name = name
        self.homeGym = homeGym
        self.shoes = shoes
        self.preferredScale = preferredScale
    }
    
}


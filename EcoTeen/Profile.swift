//
//  Profile.swift
//  EcoTeen
//
//  Created by Abhijyot Chadha on 8/1/25.
//

import Foundation

struct Profile: Codable {
    var name: String = ""
    var age: String = ""
    var grade: String = ""
    var school: String = ""
    var email: String = ""
}

class ProfileViewModel: ObservableObject {
    @Published var profile = Profile()
    
    private let userDefaults = UserDefaults.standard
    private let profileKey = "userProfile"
    
    init() {
        loadProfile()
    }
    
    func saveProfile() {
        if let encoded = try? JSONEncoder().encode(profile) {
            userDefaults.set(encoded, forKey: profileKey)
        }
    }
    
    func loadProfile() {
        if let data = userDefaults.data(forKey: profileKey),
           let decoded = try? JSONDecoder().decode(Profile.self, from: data) {
            profile = decoded
        }
    }
}
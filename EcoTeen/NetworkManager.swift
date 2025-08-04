//
//  NetworkManager.swift
//  EcoTeen
//
//  Created by Abhijyot Chadha on 8/1/25.
//

import Foundation
import Combine
import UIKit

class NetworkManager: ObservableObject {
    static let shared = NetworkManager()
    
    private let baseURL = "http://127.0.0.1:8000/api"
    private let session = URLSession.shared
    
    @Published var isAuthenticated = true  // Always authenticated for anonymous mode
    @Published var currentUser: User?
    
    private init() {
        // Anonymous mode - no authentication needed
    }
    
    // MARK: - Device ID Generation
    
    private func getDeviceId() -> String {
        // Check if device ID is already stored
        if let existingId = UserDefaults.standard.string(forKey: "anonymous_device_id") {
            return existingId
        }
        
        // Generate new device ID based on device characteristics
        let vendorId = UIDevice.current.identifierForVendor?.uuidString ?? UUID().uuidString
        let deviceModel = UIDevice.current.model
        let systemVersion = UIDevice.current.systemVersion
        
        // Create a consistent but anonymous identifier
        let combinedString = "\(vendorId)_\(deviceModel)_\(systemVersion)"
        let deviceId = combinedString.hash.description
        
        // Store for future use
        UserDefaults.standard.set(deviceId, forKey: "anonymous_device_id")
        
        return deviceId
    }
    
    // MARK: - Anonymous Authentication (No-op functions for compatibility)
    
    func register(username: String, email: String, firstName: String, lastName: String, password: String) async throws -> AuthResponse {
        // Return dummy success response for anonymous mode
        let dummyUser = User(id: 1, username: username, email: email, first_name: firstName, last_name: lastName, date_joined: "2025-01-01")
        return AuthResponse(user: dummyUser, token: "anonymous", message: "Anonymous mode - no registration needed")
    }
    
    func login(username: String, password: String) async throws -> LoginResponse {
        // Return dummy success response for anonymous mode
        return LoginResponse(token: "anonymous", user_id: 1, username: username, email: "anonymous@ecoteen.app")
    }
    
    func logout() {
        // No-op for anonymous mode
    }
    
    // MARK: - Carbon Footprint API (Anonymous)
    
    func submitAnonymousCarbonFootprint(_ data: CarbonFootprintData, ageGroup: String = "") async throws -> AnonymousCarbonFootprintResponse {
        let url = URL(string: "\(baseURL)/submit/")!
        
        // Generate consistent device ID
        let deviceId = getDeviceId()
        
        let requestBody = AnonymousCarbonFootprintRequest(
            car_miles: data.carMiles,
            bus_miles: data.busMiles,
            screen_time_hours: data.screenTimeHours,
            total_food_kg: data.totalFoodKg,
            meat_kg: data.meatKg,
            plastic_bottles_bags_cups: data.plasticBottlesBagsCups,
            plastic_utensils: data.plasticUtensils,
            shower_minutes: data.showerMinutes,
            age_group: ageGroup.isEmpty ? "16-18" : ageGroup,
            device_id: deviceId
        )
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(requestBody)
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }
        
        if httpResponse.statusCode == 201 {
            return try JSONDecoder().decode(AnonymousCarbonFootprintResponse.self, from: data)
        } else {
            let errorResponse = try? JSONDecoder().decode(ErrorResponse.self, from: data)
            throw NetworkError.submissionFailed(errorResponse?.error ?? "Failed to submit carbon footprint")
        }
    }
    
    // Legacy method for compatibility - redirects to anonymous submission
    func submitCarbonFootprint(_ data: CarbonFootprintData) async throws -> CarbonFootprintResponse {
        let anonymousResponse = try await submitAnonymousCarbonFootprint(data)
        
        // Convert anonymous response to legacy format for compatibility
        // Since we don't get the full footprint details back, we'll calculate them locally
        let emissions = CarbonFootprintData.calculateEmissions(
            carMiles: data.carMiles,
            busMiles: data.busMiles,
            screenTimeHours: data.screenTimeHours,
            totalFoodKg: data.totalFoodKg,
            meatKg: data.meatKg,
            plasticBottlesBagsCups: data.plasticBottlesBagsCups,
            plasticUtensils: data.plasticUtensils,
            showerMinutes: data.showerMinutes
        )
        
        let currentDate = ISO8601DateFormatter().string(from: Date())
        
        let backendFootprint = BackendCarbonFootprint(
            id: anonymousResponse.submission_id,
            date: currentDate,
            car_miles: data.carMiles,
            bus_miles: data.busMiles,
            screen_time_hours: data.screenTimeHours,
            total_food_kg: data.totalFoodKg,
            meat_kg: data.meatKg,
            plastic_bottles_bags_cups: data.plasticBottlesBagsCups,
            plastic_utensils: data.plasticUtensils,
            shower_minutes: data.showerMinutes,
            travel_emissions: emissions.travel,
            digital_emissions: emissions.digital,
            diet_emissions: emissions.diet,
            plastic_emissions: emissions.plastic,
            water_emissions: emissions.water,
            total_daily_emissions: anonymousResponse.total_daily_emissions,
            total_annual_emissions: anonymousResponse.total_daily_emissions * 365,
            travel_percentage: (emissions.travel / anonymousResponse.total_daily_emissions) * 100,
            digital_percentage: (emissions.digital / anonymousResponse.total_daily_emissions) * 100,
            diet_percentage: (emissions.diet / anonymousResponse.total_daily_emissions) * 100,
            plastic_percentage: (emissions.plastic / anonymousResponse.total_daily_emissions) * 100,
            water_percentage: (emissions.water / anonymousResponse.total_daily_emissions) * 100,
            impact_level: anonymousResponse.impact_level,
            created_at: currentDate,
            updated_at: currentDate
        )
        
        return CarbonFootprintResponse(
            footprint: backendFootprint,
            message: anonymousResponse.message
        )
    }
    
    // MARK: - Profile API (Anonymous - stored locally only)
    
    func updateProfile(_ profile: Profile) async throws {
        // Store profile locally only in anonymous mode
        // Could save to UserDefaults if needed
    }
    
    func fetchUserStats() async throws -> UserStats {
        // Return dummy stats for anonymous mode
        return UserStats(
            avg_daily_emissions: 8.5,
            avg_travel_emissions: 3.2,
            avg_digital_emissions: 0.8,
            avg_diet_emissions: 3.5,
            avg_plastic_emissions: 0.6,
            avg_water_emissions: 0.4,
            total_calculations: 15,
            best_daily_score: 5.2,
            worst_daily_score: 12.8,
            recent_avg_emissions: 7.9,
            trend_direction: "improving",
            last_updated: "2025-08-02"
        )
    }
}

// MARK: - Network Models

struct RegisterRequest: Codable {
    let username: String
    let email: String
    let first_name: String
    let last_name: String
    let password: String
    let password_confirm: String
}

struct LoginRequest: Codable {
    let username: String
    let password: String
}

struct AuthResponse: Codable {
    let user: User
    let token: String
    let message: String
}

struct LoginResponse: Codable {
    let token: String
    let user_id: Int
    let username: String
    let email: String
}

struct User: Codable {
    let id: Int
    let username: String
    let email: String
    let first_name: String
    let last_name: String
    let date_joined: String
}

struct CarbonFootprintRequest: Codable {
    let date: String
    let car_miles: Double
    let bus_miles: Double
    let screen_time_hours: Double
    let total_food_kg: Double
    let meat_kg: Double
    let plastic_bottles_bags_cups: Int
    let plastic_utensils: Int
    let shower_minutes: Double
}

struct CarbonFootprintResponse: Codable {
    let footprint: BackendCarbonFootprint
    let message: String
}

struct BackendCarbonFootprint: Codable {
    let id: String
    let date: String
    let car_miles: Double
    let bus_miles: Double
    let screen_time_hours: Double
    let total_food_kg: Double
    let meat_kg: Double
    let plastic_bottles_bags_cups: Int
    let plastic_utensils: Int
    let shower_minutes: Double
    let travel_emissions: Double
    let digital_emissions: Double
    let diet_emissions: Double
    let plastic_emissions: Double
    let water_emissions: Double
    let total_daily_emissions: Double
    let total_annual_emissions: Double
    let travel_percentage: Double
    let digital_percentage: Double
    let diet_percentage: Double
    let plastic_percentage: Double
    let water_percentage: Double
    let impact_level: String
    let created_at: String
    let updated_at: String
}

struct ProfileUpdateRequest: Codable {
    let name: String
    let age: String
    let grade: String
    let school: String
    let email: String
}

struct UserStats: Codable {
    let avg_daily_emissions: Double
    let avg_travel_emissions: Double
    let avg_digital_emissions: Double
    let avg_diet_emissions: Double
    let avg_plastic_emissions: Double
    let avg_water_emissions: Double
    let total_calculations: Int
    let best_daily_score: Double?
    let worst_daily_score: Double?
    let recent_avg_emissions: Double
    let trend_direction: String
    let last_updated: String
}

struct ErrorResponse: Codable {
    let error: String
    let details: [String: [String]]?
}

// MARK: - Anonymous Submission Models

struct AnonymousCarbonFootprintRequest: Codable {
    let car_miles: Double
    let bus_miles: Double
    let screen_time_hours: Double
    let total_food_kg: Double
    let meat_kg: Double
    let plastic_bottles_bags_cups: Int
    let plastic_utensils: Int
    let shower_minutes: Double
    let age_group: String
    let device_id: String
}

struct AnonymousCarbonFootprintResponse: Codable {
    let message: String
    let submission_id: String
    let total_daily_emissions: Double
    let impact_level: String
    let updated: Bool?  // Optional field to indicate if this was an update vs new submission
}

struct AnonymousCarbonFootprint: Codable {
    let id: String
    let submission_date: String
    let car_miles: Double
    let bus_miles: Double
    let screen_time_hours: Double
    let total_food_kg: Double
    let meat_kg: Double
    let plastic_bottles_bags_cups: Int
    let plastic_utensils: Int
    let shower_minutes: Double
    let travel_emissions: Double
    let digital_emissions: Double
    let diet_emissions: Double
    let plastic_emissions: Double
    let water_emissions: Double
    let total_daily_emissions: Double
    let impact_level: String
    let age_group: String
}

enum NetworkError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case submissionFailed(String)
    case fetchFailed(String)
    case decodingError
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid response from server"
        case .submissionFailed(let message):
            return "Submission failed: \(message)"
        case .fetchFailed(let message):
            return "Fetch failed: \(message)"
        case .decodingError:
            return "Failed to decode server response"
        }
    }
}
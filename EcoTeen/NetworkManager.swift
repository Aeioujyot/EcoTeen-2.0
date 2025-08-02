//
//  NetworkManager.swift
//  EcoTeen
//
//  Created by Abhijyot Chadha on 8/1/25.
//

import Foundation
import Combine

class NetworkManager: ObservableObject {
    static let shared = NetworkManager()
    
    private let baseURL = "http://localhost:8000/api"
    private let session = URLSession.shared
    
    @Published var isAuthenticated = false
    @Published var currentUser: User?
    
    private var authToken: String? {
        get {
            UserDefaults.standard.string(forKey: "auth_token")
        }
        set {
            UserDefaults.standard.set(newValue, forKey: "auth_token")
        }
    }
    
    private init() {
        // Check if user is already authenticated
        if let token = authToken, !token.isEmpty {
            isAuthenticated = true
            // Could fetch user details here if needed
        }
    }
    
    // MARK: - Authentication
    
    func register(username: String, email: String, firstName: String, lastName: String, password: String) async throws -> AuthResponse {
        let url = URL(string: "\(baseURL)/auth/register/")!
        
        let requestBody = RegisterRequest(
            username: username,
            email: email,
            first_name: firstName,
            last_name: lastName,
            password: password,
            password_confirm: password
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
            let authResponse = try JSONDecoder().decode(AuthResponse.self, from: data)
            
            // Store token and update auth state
            authToken = authResponse.token
            currentUser = authResponse.user
            
            await MainActor.run {
                isAuthenticated = true
            }
            
            return authResponse
        } else {
            let errorResponse = try? JSONDecoder().decode(ErrorResponse.self, from: data)
            throw NetworkError.authenticationFailed(errorResponse?.error ?? "Registration failed")
        }
    }
    
    func login(username: String, password: String) async throws -> LoginResponse {
        let url = URL(string: "\(baseURL)/auth/login/")!
        
        let requestBody = LoginRequest(username: username, password: password)
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(requestBody)
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }
        
        if httpResponse.statusCode == 200 {
            let loginResponse = try JSONDecoder().decode(LoginResponse.self, from: data)
            
            // Store token and update auth state
            authToken = loginResponse.token
            
            await MainActor.run {
                isAuthenticated = true
            }
            
            return loginResponse
        } else {
            let errorResponse = try? JSONDecoder().decode(ErrorResponse.self, from: data)
            throw NetworkError.authenticationFailed(errorResponse?.error ?? "Login failed")
        }
    }
    
    func logout() {
        authToken = nil
        currentUser = nil
        isAuthenticated = false
    }
    
    // MARK: - Carbon Footprint API
    
    func submitCarbonFootprint(_ data: CarbonFootprintData) async throws -> CarbonFootprintResponse {
        guard let token = authToken else {
            throw NetworkError.notAuthenticated
        }
        
        let url = URL(string: "\(baseURL)/footprints/create/")!
        
        let requestBody = CarbonFootprintRequest(
            date: ISO8601DateFormatter().string(from: data.date).prefix(10).description, // YYYY-MM-DD format
            car_miles: data.carMiles,
            bus_miles: data.busMiles,
            screen_time_hours: data.screenTimeHours,
            total_food_kg: data.totalFoodKg,
            meat_kg: data.meatKg,
            plastic_bottles_bags_cups: data.plasticBottlesBagsCups,
            plastic_utensils: data.plasticUtensils,
            shower_minutes: data.showerMinutes
        )
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Token \(token)", forHTTPHeaderField: "Authorization")
        request.httpBody = try JSONEncoder().encode(requestBody)
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }
        
        if httpResponse.statusCode == 201 {
            return try JSONDecoder().decode(CarbonFootprintResponse.self, from: data)
        } else {
            let errorResponse = try? JSONDecoder().decode(ErrorResponse.self, from: data)
            throw NetworkError.submissionFailed(errorResponse?.error ?? "Failed to submit carbon footprint")
        }
    }
    
    // MARK: - Profile API
    
    func updateProfile(_ profile: Profile) async throws {
        guard let token = authToken else {
            throw NetworkError.notAuthenticated
        }
        
        let url = URL(string: "\(baseURL)/user/profile/")!
        
        let requestBody = ProfileUpdateRequest(
            name: profile.name,
            age: profile.age,
            grade: profile.grade,
            school: profile.school,
            email: profile.email
        )
        
        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Token \(token)", forHTTPHeaderField: "Authorization")
        request.httpBody = try JSONEncoder().encode(requestBody)
        
        let (_, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }
        
        if httpResponse.statusCode != 200 {
            throw NetworkError.submissionFailed("Failed to update profile")
        }
    }
    
    func fetchUserStats() async throws -> UserStats {
        guard let token = authToken else {
            throw NetworkError.notAuthenticated
        }
        
        let url = URL(string: "\(baseURL)/user/stats/")!
        
        var request = URLRequest(url: url)
        request.setValue("Token \(token)", forHTTPHeaderField: "Authorization")
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }
        
        if httpResponse.statusCode == 200 {
            return try JSONDecoder().decode(UserStats.self, from: data)
        } else {
            throw NetworkError.fetchFailed("Failed to fetch user stats")
        }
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

enum NetworkError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case notAuthenticated
    case authenticationFailed(String)
    case submissionFailed(String)
    case fetchFailed(String)
    case decodingError
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid response from server"
        case .notAuthenticated:
            return "Not authenticated. Please log in."
        case .authenticationFailed(let message):
            return "Authentication failed: \(message)"
        case .submissionFailed(let message):
            return "Submission failed: \(message)"
        case .fetchFailed(let message):
            return "Fetch failed: \(message)"
        case .decodingError:
            return "Failed to decode server response"
        }
    }
}
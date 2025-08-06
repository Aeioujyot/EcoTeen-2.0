//
//  CarbonFootprintViewModel.swift
//  EcoTeen
//
//  Created by Abhijyot Chadha on 8/1/25.
//

import Foundation
import SwiftUI

class CarbonFootprintViewModel: ObservableObject {
    @Published var footprintData = CarbonFootprintData()
    @Published var currentResult: CarbonFootprintResult?
    @Published var savedResults: [CarbonFootprintResult] = []
    @Published var isSubmittingToBackend = false
    @Published var backendSyncStatus: BackendSyncStatus = .idle
    @Published var selectedDate = Date() // Default to today
    
    private let userDefaults = UserDefaults.standard
    private let resultsKey = "savedCarbonFootprintResults"
    private let networkManager = NetworkManager.shared
    
    init() {
        loadSavedResults()
    }
    
    enum BackendSyncStatus {
        case idle
        case syncing
        case success
        case failure(String)
    }
    
    func calculateFootprint() {
        let equivalentTrees = Int(16.6 * footprintData.totalDailyEmissions - 369)
        
        let result = CarbonFootprintResult(
            date: selectedDate, // Use the selected date instead of current date
            dailyEmissions: footprintData.totalDailyEmissions,
            annualEmissions: footprintData.totalAnnualEmissions,
            equivalentTrees: equivalentTrees,
            travelPercentage: footprintData.travelPercentage,
            digitalPercentage: footprintData.digitalPercentage,
            dietPercentage: footprintData.dietPercentage,
            plasticPercentage: footprintData.plasticPercentage,
            waterPercentage: footprintData.waterPercentage,
            footprintData: footprintData
        )
        
        currentResult = result
    }
    
    func saveCurrentResult() {
        if let result = currentResult {
            // Check if there's already a result for the selected date
            let calendar = Calendar.current
            let selectedDateStart = calendar.startOfDay(for: selectedDate)
            
            // Remove any existing result from the selected date
            savedResults.removeAll { existingResult in
                calendar.isDate(existingResult.date, inSameDayAs: selectedDateStart)
            }
            
            // Add the new result
            savedResults.append(result)
            saveToPersistence()
            
            // Always sync to backend in anonymous mode
            syncToBackend()
        }
    }
    
    func syncToBackend() {
        // No authentication check needed for anonymous mode
        isSubmittingToBackend = true
        backendSyncStatus = .syncing
        
        Task {
            do {
                // Use anonymous submission directly
                let response = try await networkManager.submitAnonymousCarbonFootprint(footprintData)
                
                await MainActor.run {
                    isSubmittingToBackend = false
                    backendSyncStatus = .success
                    print("iOS Backend Sync Success: \(response.message)")
                    print("Submission ID: \(response.submission_id)")
                    print("Total emissions: \(response.total_daily_emissions)")
                    
                    // Reset status after 3 seconds
                    DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                        self.backendSyncStatus = .idle
                    }
                }
            } catch {
                await MainActor.run {
                    isSubmittingToBackend = false
                    backendSyncStatus = .failure(error.localizedDescription)
                    print("iOS Backend Sync Failed: \(error.localizedDescription)")
                    
                    // Reset status after 5 seconds
                    DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
                        self.backendSyncStatus = .idle
                    }
                }
            }
        }
    }
    
    func getEmissionColor(for value: Double) -> Color {
        switch value {
        case 0..<7:
            return .green
        case 7..<13:
            return Color(red: 0.54, green: 0.76, blue: 0.29) // Light Green
        case 13..<20:
            return .yellow
        case 20..<27:
            return .orange
        default:
            return .red
        }
    }
    
    func getMostRecentResult() -> CarbonFootprintResult? {
        return savedResults.sorted { $0.date > $1.date }.first
    }
    
    func getResultsForLastDays(_ days: Int) -> [CarbonFootprintResult] {
        let calendar = Calendar.current
        let startDate = calendar.date(byAdding: .day, value: -days, to: Date()) ?? Date()
        return savedResults.filter { $0.date >= startDate }.sorted { $0.date < $1.date }
    }
    
    func getMonthlyAverage() -> Double {
        let lastMonthResults = getResultsForLastDays(30)
        guard !lastMonthResults.isEmpty else { return 0 }
        let total = lastMonthResults.reduce(0) { $0 + $1.dailyEmissions }
        return total / Double(lastMonthResults.count)
    }
    
    func getDailyAverages() -> [(date: Date, emissions: Double)] {
        let calendar = Calendar.current
        var dailyAverages: [Date: [Double]] = [:]
        
        for result in savedResults {
            let dayStart = calendar.startOfDay(for: result.date)
            if dailyAverages[dayStart] == nil {
                dailyAverages[dayStart] = []
            }
            dailyAverages[dayStart]?.append(result.dailyEmissions)
        }
        
        return dailyAverages.compactMap { (date, emissions) in
            let average = emissions.reduce(0, +) / Double(emissions.count)
            return (date: date, emissions: average)
        }.sorted { $0.date < $1.date }
    }
    
    private func saveToPersistence() {
        if let encoded = try? JSONEncoder().encode(savedResults) {
            userDefaults.set(encoded, forKey: resultsKey)
        }
    }
    
    private func loadSavedResults() {
        if let data = userDefaults.data(forKey: resultsKey),
           let decoded = try? JSONDecoder().decode([CarbonFootprintResult].self, from: data) {
            savedResults = decoded
        }
    }
    
    func clearFootprintData() {
        footprintData = CarbonFootprintData()
    }
    
    // Load existing data for the selected date if it exists
    func loadDataForSelectedDate() {
        let calendar = Calendar.current
        let selectedDateStart = calendar.startOfDay(for: selectedDate)
        
        // Find existing result for the selected date
        if let existingResult = savedResults.first(where: { existingResult in
            calendar.isDate(existingResult.date, inSameDayAs: selectedDateStart)
        }) {
            // Load the existing data into the form
            footprintData = existingResult.footprintData
            currentResult = existingResult
        } else {
            // Clear the form for a new entry
            clearFootprintData()
            currentResult = nil
        }
    }
    
    // Check if there's existing data for the selected date
    func hasDataForSelectedDate() -> Bool {
        let calendar = Calendar.current
        let selectedDateStart = calendar.startOfDay(for: selectedDate)
        
        return savedResults.contains { existingResult in
            calendar.isDate(existingResult.date, inSameDayAs: selectedDateStart)
        }
    }
}
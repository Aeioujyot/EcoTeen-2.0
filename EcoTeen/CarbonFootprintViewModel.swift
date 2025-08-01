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
    
    private let userDefaults = UserDefaults.standard
    private let resultsKey = "savedCarbonFootprintResults"
    
    init() {
        loadSavedResults()
    }
    
    func calculateFootprint() {
        let result = CarbonFootprintResult(
            date: Date(),
            dailyEmissions: footprintData.totalDailyEmissions,
            annualEmissions: footprintData.totalAnnualEmissions,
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
            // Check if there's already a result for today
            let calendar = Calendar.current
            let todayStart = calendar.startOfDay(for: Date())
            
            // Remove any existing result from today
            savedResults.removeAll { existingResult in
                calendar.isDate(existingResult.date, inSameDayAs: todayStart)
            }
            
            // Add the new result
            savedResults.append(result)
            saveToPersistence()
        }
    }
    
    func getEmissionColor(for value: Double) -> Color {
        switch value {
        case 0..<5:
            return .green
        case 5..<10:
            return .yellow
        case 10..<15:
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
}
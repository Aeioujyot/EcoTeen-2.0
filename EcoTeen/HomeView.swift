//
//  HomeView.swift
//  EcoTeen
//
//  Created by Abhijyot Chadha on 8/1/25.
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var viewModel: CarbonFootprintViewModel
    @Binding var selectedTab: Int
    @StateObject private var suggestionManager = WeeklySuggestionManager()
    @Environment(\.horizontalSizeClass) var horizontalSizeClass
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    VStack(spacing: DeviceScale.isPad ? 25 : 15) {
                        Image(systemName: "leaf.circle.fill")
                            .font(.system(size: DeviceScale.largeIconSize))
                            .foregroundColor(.green)
                        
                        Text("Welcome to EcoTeen!")
                            .font(.system(size: DeviceScale.largeTitleSize, weight: .bold))
                        
                        Text("Track your carbon footprint and help save the planet")
                            .font(.system(size: DeviceScale.headlineSize))
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, DeviceScale.mediumPadding)
                    }
                    .padding(.top, DeviceScale.largePadding)
                    
                    // Weekly Suggestion Section
                    WeeklySuggestionCard(suggestion: suggestionManager.currentSuggestion)
                        .padding(.horizontal)
                    
                    if let mostRecent = viewModel.getMostRecentResult() {
                        RecentFootprintCard(result: mostRecent)
                            .padding(.horizontal)
                    }
                    
                    VStack(spacing: 15) {
                        Button(action: { selectedTab = 1 }) {
                            InfoCard(
                                icon: "chart.pie.fill",
                                title: "Track Your Impact",
                                description: "Calculate your daily carbon footprint based on your lifestyle choices",
                                color: .green
                            )
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        Button(action: { selectedTab = 3 }) {
                            InfoCard(
                                icon: "lightbulb.fill",
                                title: "Get Personalized Tips",
                                description: "Receive suggestions tailored to your habits to reduce emissions",
                                color: .teal
                            )
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        InfoCard(
                            icon: "person.3.fill",
                            title: "Join the Movement",
                            description: "Be part of the generation fighting climate change",
                            color: .green
                        )
                    }
                    .padding(.horizontal)
                    
                    VStack(spacing: DeviceScale.isPad ? 15 : 10) {
                        Text("Did You Know?")
                            .font(.system(size: DeviceScale.headlineSize, weight: .semibold))
                        
                        Text("The average teenager produces about 4,500 kg of CO₂ per year. Let's work together to reduce this!")
                            .font(.system(size: DeviceScale.bodySize))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, DeviceScale.mediumPadding)
                            .foregroundColor(.secondary)
                    }
                    .padding(DeviceScale.mediumPadding)
                    .background(Color.green.opacity(0.1))
                    .cornerRadius(DeviceScale.isPad ? 20 : 15)
                    .padding(.horizontal)
                    
                    Spacer(minLength: 50)
                }
            }
            .navigationBarHidden(true)
            .background(Color("BackgroundColor"))
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

struct RecentFootprintCard: View {
    let result: CarbonFootprintResult
    @EnvironmentObject var viewModel: CarbonFootprintViewModel
    @State private var showingImprovementTips = false
    
    var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }
    
    var body: some View {
        VStack(spacing: DeviceScale.isPad ? 20 : 15) {
            HStack {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Your Recent Footprint")
                        .font(.system(size: DeviceScale.headlineSize, weight: .semibold))
                    Text(dateFormatter.string(from: result.date))
                        .font(.system(size: DeviceScale.captionSize))
                        .foregroundColor(.secondary)
                }
                Spacer()
                Image(systemName: "leaf.fill")
                    .font(.system(size: DeviceScale.mediumIconSize))
                    .foregroundColor(.green)
            }
            
            HStack(alignment: .bottom, spacing: 5) {
                Text("\(result.dailyEmissions, specifier: "%.1f")")
                    .font(.system(size: 40))
                    .bold()
                    .foregroundColor(viewModel.getEmissionColor(for: result.dailyEmissions))
                Text("kg CO₂/day")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .padding(.bottom, 8)
            }
            
            HStack {
                ForEach([
                    ("car.fill", result.travelPercentage, Color.blue, "Travel"),
                    ("iphone", result.digitalPercentage, Color.purple, "Digital"),
                    ("fork.knife", result.dietPercentage, Color.orange, "Diet"),
                    ("trash.fill", result.plasticPercentage, Color.red, "Plastic"),
                    ("drop.fill", result.waterPercentage, Color.cyan, "Water")
                ], id: \.0) { icon, percentage, color, label in
                    VStack(spacing: 5) {
                        Image(systemName: icon)
                            .font(.system(size: 20))
                            .foregroundColor(color)
                        Text("\(Int(percentage))%")
                            .font(.caption2)
                            .bold()
                        Text(label)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            
            VStack(spacing: 10) {
                Text(result.impactLevel)
                    .font(.caption)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
                    .background(backgroundColorForImpact(result.impactLevel))
                    .foregroundColor(.white)
                    .cornerRadius(20)
                
                // Show improvement button if not excellent
                if result.impactLevel != "Excellent" {
                    Button(action: {
                        showingImprovementTips = true
                    }) {
                        HStack(spacing: 8) {
                            Image(systemName: "lightbulb.fill")
                                .font(.caption)
                            Text("How can I Improve This?")
                                .font(.caption)
                                .fontWeight(.semibold)
                        }
                        .padding(.horizontal, 15)
                        .padding(.vertical, 8)
                        .background(Color.orange.opacity(0.1))
                        .foregroundColor(.orange)
                        .cornerRadius(15)
                        .overlay(
                            RoundedRectangle(cornerRadius: 15)
                                .stroke(Color.orange.opacity(0.3), lineWidth: 1)
                        )
                    }
                }
            }
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(20)
        .sheet(isPresented: $showingImprovementTips) {
            ImprovementTipsView(result: result)
        }
    }
    
    func backgroundColorForImpact(_ impact: String) -> Color {
        switch impact {
        case "Excellent":
            return .green
        case "Good":
            return .teal
        case "Average":
            return .green
        case "High":
            return .orange
        default:
            return .blue
        }
    }
}

struct WeeklySuggestionCard: View {
    let suggestion: WeeklySuggestion
    
    var body: some View {
        VStack(spacing: 15) {
            HStack {
                VStack(alignment: .leading, spacing: 5) {
                    Text("🌟 Suggestion of the Week")
                        .font(.caption)
                        .foregroundColor(.green)
                        .fontWeight(.semibold)
                    Text(suggestion.title)
                        .font(.headline)
                        .bold()
                }
                Spacer()
                Image(systemName: suggestion.icon)
                    .font(.system(size: 30))
                    .foregroundColor(suggestion.color)
            }
            
            Text(suggestion.description)
                .font(.body)
                .foregroundColor(.secondary)
            
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "target")
                            .font(.caption)
                            .foregroundColor(.green)
                        Text("Challenge:")
                            .font(.caption)
                            .fontWeight(.semibold)
                    }
                    Text(suggestion.challenge)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 8) {
                    HStack {
                        Text("Impact:")
                            .font(.caption)
                            .fontWeight(.semibold)
                        Image(systemName: "leaf.fill")
                            .font(.caption)
                            .foregroundColor(.green)
                    }
                    Text(suggestion.impact)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.top, 5)
        }
        .padding()
        .background(
            LinearGradient(
                colors: [Color.green.opacity(0.05), Color.teal.opacity(0.1)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.green.opacity(0.2), lineWidth: 1)
        )
    }
}

struct InfoCard: View {
    let icon: String
    let title: String
    let description: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 15) {
            Image(systemName: icon)
                .font(.system(size: 40))
                .foregroundColor(color)
                .frame(width: 60)
            
            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(Color("PrimaryText"))
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(Color("SecondaryText"))
            }
            
            Spacer()
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(15)
    }
}

struct ImprovementTipsView: View {
    let result: CarbonFootprintResult
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 25) {
                    // Header Section
                    VStack(spacing: 15) {
                        ZStack {
                            Circle()
                                .foregroundColor(Color.orange.opacity(0.2))
                                .frame(width: 100, height: 100)
                            
                            Image(systemName: "lightbulb.fill")
                                .font(.system(size: 50))
                                .foregroundColor(.orange)
                        }
                        
                        Text("How to Improve Your Footprint")
                            .font(.title2)
                            .bold()
                            .multilineTextAlignment(.center)
                        
                        Text("Your current impact level: \(result.impactLevel)")
                            .font(.subheadline)
                            .padding(.horizontal, 15)
                            .padding(.vertical, 5)
                            .background(backgroundColorForImpact(result.impactLevel))
                            .foregroundColor(.white)
                            .cornerRadius(15)
                    }
                    .padding(.top, 20)
                    
                    // Current Emissions Display
                    VStack(spacing: 10) {
                        Text("Your Daily Emissions")
                            .font(.headline)
                        
                        HStack(alignment: .bottom, spacing: 5) {
                            Text("\(result.dailyEmissions, specifier: "%.1f")")
                                .font(.system(size: 36))
                                .bold()
                                .foregroundColor(.orange)
                            Text("kg CO₂")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .padding(.bottom, 6)
                        }
                        
                        Text("Target: Under 5.0 kg CO₂ for 'Excellent' rating")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    .background(Color.orange.opacity(0.1))
                    .cornerRadius(15)
                    .padding(.horizontal)
                    
                    // Detailed Tips Section
                    VStack(alignment: .leading, spacing: 20) {
                        Text("🎯 Personalized Action Plan")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        ForEach(getDetailedImprovementTips(), id: \.title) { tip in
                            ImprovementTipCard(tip: tip)
                                .padding(.horizontal)
                        }
                    }
                    
                    // Priority Areas Section
                    VStack(alignment: .leading, spacing: 15) {
                        Text("📊 Your Biggest Impact Areas")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        let sortedCategories = [
                            ("Travel", result.travelPercentage, Color.blue, "car.fill"),
                            ("Diet", result.dietPercentage, Color.orange, "fork.knife"),
                            ("Digital", result.digitalPercentage, Color.purple, "iphone"),
                            ("Plastic", result.plasticPercentage, Color.red, "trash.fill"),
                            ("Water", result.waterPercentage, Color.cyan, "drop.fill")
                        ].sorted { $0.1 > $1.1 }
                        
                        ForEach(Array(sortedCategories.enumerated()), id: \.offset) { index, category in
                            if category.1 > 10 { // Only show categories above 10%
                                HStack {
                                    Text("\(index + 1).")
                                        .font(.headline)
                                        .foregroundColor(.orange)
                                        .frame(width: 25)
                                    
                                    Image(systemName: category.3)
                                        .foregroundColor(category.2)
                                        .frame(width: 30)
                                    
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(category.0)
                                            .font(.subheadline)
                                            .fontWeight(.semibold)
                                        Text("\(Int(category.1))% of your footprint")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                    
                                    Spacer()
                                    
                                    Text("Focus Here!")
                                        .font(.caption)
                                        .fontWeight(.semibold)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(category.2.opacity(0.2))
                                        .foregroundColor(category.2)
                                        .cornerRadius(8)
                                }
                                .padding()
                                .background(Color.gray.opacity(0.05))
                                .cornerRadius(12)
                                .padding(.horizontal)
                            }
                        }
                    }
                    
                    Spacer(minLength: 20)
                }
            }
            .navigationTitle("Improvement Tips")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    func backgroundColorForImpact(_ impact: String) -> Color {
        switch impact {
        case "Excellent":
            return .green
        case "Good":
            return .teal
        case "Average":
            return .orange
        case "High":
            return .red
        default:
            return .purple
        }
    }
    
    func getDetailedImprovementTips() -> [DetailedTip] {
        var tips: [DetailedTip] = []
        
        // Travel tips based on actual usage
        if result.footprintData.carMiles > 15 {
            tips.append(DetailedTip(
                title: "🚗 Reduce Car Travel",
                description: "You drove \(Int(result.footprintData.carMiles)) miles today. This accounts for \(Int(result.travelPercentage))% of your footprint.",
                actions: [
                    "Try carpooling with friends for school trips",
                    "Walk or bike for trips under 2 miles",
                    "Use public transportation when available",
                    "Combine multiple errands into one trip"
                ],
                impact: "Could reduce daily emissions by \(String(format: "%.1f", result.footprintData.travelEmissions * 0.5)) kg CO₂"
            ))
        }
        
        // Diet tips based on meat percentage
        let meatPercentage = result.footprintData.totalFoodKg > 0 ? (result.footprintData.meatKg / result.footprintData.totalFoodKg) * 100 : 0
        if meatPercentage > 50 {
            tips.append(DetailedTip(
                title: "🥗 Reduce Meat Consumption",
                description: "You ate \(Int(meatPercentage))% meat today. Diet makes up \(Int(result.dietPercentage))% of your footprint.",
                actions: [
                    "Try 'Meatless Mondays' - go vegetarian one day per week",
                    "Replace one meat meal with plant-based protein",
                    "Choose chicken or fish instead of beef when eating meat",
                    "Try plant-based milk alternatives (oat, almond, soy)"
                ],
                impact: "Could reduce daily emissions by \(String(format: "%.1f", result.footprintData.dietEmissions * 0.3)) kg CO₂"
            ))
        }
        
        // Digital usage tips
        if result.footprintData.screenTimeHours > 6 {
            tips.append(DetailedTip(
                title: "📱 Optimize Digital Usage",
                description: "You had \(Int(result.footprintData.screenTimeHours)) hours of screen time today.",
                actions: [
                    "Set screen time limits on your most-used apps",
                    "Use 'Do Not Disturb' during homework/sleep",
                    "Choose outdoor activities over screen time when possible",
                    "Lower screen brightness to save battery"
                ],
                impact: "Could reduce daily emissions by \(String(format: "%.1f", result.footprintData.digitalEmissions * 0.25)) kg CO₂"
            ))
        }
        
        // Plastic usage tips
        if result.footprintData.plasticBottlesBagsCups > 5 {
            tips.append(DetailedTip(
                title: "♻️ Cut Plastic Waste",
                description: "You used \(result.footprintData.plasticBottlesBagsCups) plastic items today.",
                actions: [
                    "Carry a reusable water bottle everywhere",
                    "Bring reusable bags when shopping",
                    "Say no to plastic straws and utensils",
                    "Choose products with minimal packaging"
                ],
                impact: "Could reduce daily emissions by \(String(format: "%.1f", result.footprintData.plasticEmissions * 0.7)) kg CO₂"
            ))
        }
        
        // Water usage tips
        if result.footprintData.showerMinutes > 10 {
            tips.append(DetailedTip(
                title: "🚿 Save Hot Water",
                description: "Your \(Int(result.footprintData.showerMinutes))-minute shower used significant energy for heating.",
                actions: [
                    "Set a 8-minute timer for showers",
                    "Turn off water while soaping up",
                    "Take cooler showers when possible",
                    "Fix any leaky faucets or showerheads"
                ],
                impact: "Could reduce daily emissions by \(String(format: "%.1f", result.footprintData.waterEmissions * 0.4)) kg CO₂"
            ))
        }
        
        return tips
    }
}

struct DetailedTip {
    let title: String
    let description: String
    let actions: [String]
    let impact: String
}

struct ImprovementTipCard: View {
    let tip: DetailedTip
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text(tip.title)
                .font(.headline)
            
            Text(tip.description)
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Action Steps:")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.green)
                
                ForEach(tip.actions, id: \.self) { action in
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                            .font(.caption)
                            .padding(.top, 2)
                        
                        Text(action)
                            .font(.caption)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            
            HStack {
                Image(systemName: "leaf.fill")
                    .foregroundColor(.green)
                    .font(.caption)
                Text(tip.impact)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.green)
            }
            .padding(.top, 5)
        }
        .padding()
        .background(Color.green.opacity(0.05))
        .cornerRadius(15)
        .overlay(
            RoundedRectangle(cornerRadius: 15)
                .stroke(Color.green.opacity(0.2), lineWidth: 1)
        )
    }
}
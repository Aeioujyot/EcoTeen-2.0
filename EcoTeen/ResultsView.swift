//
//  ResultsView.swift
//  EcoTeen
//
//  Created by Abhijyot Chadha on 8/1/25.
//

import SwiftUI

struct ResultsView: View {
    let result: CarbonFootprintResult
    @ObservedObject var viewModel: CarbonFootprintViewModel
    @Environment(\.dismiss) var dismiss
    @State private var shouldSaveOnDismiss = true
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    VStack(spacing: 10) {
                        Text("Your Carbon Footprint")
                            .font(.system(size: DeviceScale.titleSize, weight: .bold))
                        
                        Text("\(result.dailyEmissions, specifier: "%.1f") kg CO₂/day")
                            .font(.system(size: DeviceScale.largeTitleSize, weight: .bold))
                            .foregroundColor(viewModel.getEmissionColor(for: result.dailyEmissions))
                        
                        HStack(spacing: 40) {
                            VStack(spacing: 5) {
                                Text("\(result.annualEmissions, specifier: "%.0f")")
                                    .font(.title2)
                                    .bold()
                                Text("kg CO₂/year")
                                    .font(.caption)
                                    .foregroundColor(Color("SecondaryText"))
                            }
                            
                            Rectangle()
                                .foregroundColor(Color("SecondaryText").opacity(0.3))
                                .frame(width: 1, height: 40)
                            
                            VStack(spacing: 5) {
                                if result.equivalentTrees <= 0 {
                                    Text("🌟")
                                        .font(.title)
                                    Text("Amazing! You're living")
                                        .font(.caption)
                                        .foregroundColor(Color("SecondaryText"))
                                    Text("within Earth's capacity!")
                                        .font(.caption)
                                        .foregroundColor(Color("SecondaryText"))
                                } else {
                                    Text("\(result.equivalentTrees)")
                                        .font(.title2)
                                        .bold()
                                    Text("trees needed")
                                        .font(.caption)
                                        .foregroundColor(Color("SecondaryText"))
                                }
                            }
                        }
                        
                        Text("Impact Level: \(result.impactLevel)")
                            .font(.headline)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .background(backgroundColorForImpact(result.impactLevel))
                            .foregroundColor(.white)
                            .cornerRadius(20)
                    }
                    .padding()
                    
                    // Backend Sync Status
                    BackendSyncStatusView(viewModel: viewModel)
                        .padding(.horizontal)
                    
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Breakdown")
                            .font(.headline)
                        
                        ProgressBar(label: "Travel", percentage: result.travelPercentage, color: .blue)
                        ProgressBar(label: "Digital", percentage: result.digitalPercentage, color: .purple)
                        ProgressBar(label: "Diet", percentage: result.dietPercentage, color: .orange)
                        ProgressBar(label: "Plastic", percentage: result.plasticPercentage, color: .red)
                        ProgressBar(label: "Water", percentage: result.waterPercentage, color: .cyan)
                    }
                    .padding()
                    .background(Color("CardBackground"))
                    .cornerRadius(15)
                    .padding(.horizontal)
                    
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Tips to Reduce Your Footprint")
                            .font(.headline)
                        
                        ForEach(result.tips, id: \.self) { tip in
                            HStack(alignment: .top) {
                                Image(systemName: "leaf.fill")
                                    .foregroundColor(.green)
                                Text(tip)
                                    .font(.body)
                            }
                        }
                    }
                    .padding()
                    .background(Color.green.opacity(0.1))
                    .cornerRadius(15)
                    .padding(.horizontal)
                    
                    HStack(spacing: 20) {
                        Button(action: {
                            viewModel.saveCurrentResult()
                            dismiss()
                        }) {
                            Text("Save Result")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.blue)
                                .foregroundColor(.white)
                                .cornerRadius(10)
                        }
                        
                        Button(action: {
                            // Don't save when calculating again
                            shouldSaveOnDismiss = false
                            dismiss()
                        }) {
                            Text("Calculate Again")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color("CardBackground"))
                                .foregroundColor(Color("PrimaryText"))
                                .cornerRadius(10)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
        }
        .onDisappear {
            // Auto-save when sheet is dismissed by swiping down, but not when "Calculate Again" is pressed
            if shouldSaveOnDismiss {
                viewModel.saveCurrentResult()
            }
        }
    }
    
    func backgroundColorForImpact(_ impact: String) -> Color {
        switch impact {
        case "Excellent":
            return .green
        case "Good":
            return Color(red: 0.54, green: 0.76, blue: 0.29) // Light Green
        case "Average":
            return .yellow
        case "High":
            return .orange
        case "Very High":
            return .red
        default:
            return .purple
        }
    }
}

struct ProgressBar: View {
    let label: String
    let percentage: Double
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text(label)
                    .font(.subheadline)
                Spacer()
                Text("\(Int(percentage))%")
                    .font(.caption)
                    .foregroundColor(Color("SecondaryText"))
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .foregroundColor(Color("CardBackground"))
                        .frame(height: 10)
                        .cornerRadius(5)
                    
                    Rectangle()
                        .foregroundColor(color)
                        .frame(width: geometry.size.width * (percentage / 100), height: 10)
                        .cornerRadius(5)
                }
            }
            .frame(height: 10)
        }
    }
}

struct BackendSyncStatusView: View {
    @ObservedObject var viewModel: CarbonFootprintViewModel
    
    var body: some View {
        switch viewModel.backendSyncStatus {
        case .idle:
            EmptyView()
        case .syncing:
            HStack {
                ProgressView()
                    .scaleEffect(0.8)
                Text("Syncing to cloud...")
                    .font(.caption)
                Spacer()
            }
            .padding()
            .background(Color.blue.opacity(0.1))
            .cornerRadius(10)
        case .success:
            HStack {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green)
                Text("Synced to cloud successfully")
                    .font(.caption)
                Spacer()
            }
            .padding()
            .background(Color.green.opacity(0.1))
            .cornerRadius(10)
        case .failure(let message):
            HStack {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundColor(.orange)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Sync failed - saved locally")
                        .font(.caption)
                        .fontWeight(.semibold)
                    Text(message)
                        .font(.caption2)
                        .foregroundColor(Color("SecondaryText"))
                }
                Spacer()
            }
            .padding()
            .background(Color.orange.opacity(0.1))
            .cornerRadius(10)
        }
    }
}
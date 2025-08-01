//
//  CalculatorView.swift
//  EcoTeen
//
//  Created by Abhijyot Chadha on 8/1/25.
//

import SwiftUI

struct CalculatorView: View {
    @EnvironmentObject var viewModel: CarbonFootprintViewModel
    @State private var showingResults = false
    @State private var numberOfMeals: Double = 3
    @State private var meatPercentage: Double = 0.3
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Travel Section
                    VStack(alignment: .leading, spacing: 15) {
                        Label("Travel", systemImage: "car.fill")
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Image(systemName: "car.fill")
                                    .foregroundColor(.blue)
                                    .frame(width: 25)
                                Text("Miles by car: \(Int(viewModel.footprintData.carMiles))")
                            }
                            Slider(value: $viewModel.footprintData.carMiles, in: 0...50, step: 1)
                                .accentColor(.green)
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Image(systemName: "bus.fill")
                                    .foregroundColor(.green)
                                    .frame(width: 25)
                                Text("Miles by bus: \(Int(viewModel.footprintData.busMiles))")
                            }
                            Slider(value: $viewModel.footprintData.busMiles, in: 0...30, step: 1)
                                .accentColor(.teal)
                        }
                    }
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(15)
                    
                    // Digital Usage Section
                    VStack(alignment: .leading, spacing: 15) {
                        Label("Digital Usage", systemImage: "iphone")
                            .font(.headline)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Image(systemName: "iphone")
                                    .foregroundColor(.purple)
                                    .frame(width: 25)
                                Text("Screen time: \(Int(viewModel.footprintData.screenTimeHours)) hours")
                            }
                            Slider(value: $viewModel.footprintData.screenTimeHours, in: 0...12, step: 0.5)
                                .accentColor(.green)
                        }
                    }
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(15)
                    
                    // Diet Section
                    VStack(alignment: .leading, spacing: 15) {
                        Label("Diet", systemImage: "fork.knife")
                            .font(.headline)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Number of meals: \(Int(numberOfMeals))")
                            Slider(value: $numberOfMeals, in: 1...5, step: 1)
                                .accentColor(.teal)
                                .onChange(of: numberOfMeals) { newValue in
                                    viewModel.footprintData.totalFoodKg = newValue * CarbonFootprintData.averageMealWeight
                                    viewModel.footprintData.meatKg = viewModel.footprintData.totalFoodKg * meatPercentage
                                }
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Meat percentage: \(Int(meatPercentage * 100))%")
                            Slider(value: $meatPercentage, in: 0...1)
                                .accentColor(.teal)
                                .onChange(of: meatPercentage) { newValue in
                                    viewModel.footprintData.meatKg = viewModel.footprintData.totalFoodKg * newValue
                                }
                        }
                        
                        Text("Total food: \(viewModel.footprintData.totalFoodKg, specifier: "%.1f") kg, Meat: \(viewModel.footprintData.meatKg, specifier: "%.1f") kg")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(15)
                    
                    // Plastic Usage Section
                    VStack(alignment: .leading, spacing: 15) {
                        Label("Plastic Usage", systemImage: "trash.fill")
                            .font(.headline)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Image(systemName: "waterbottle.fill")
                                    .foregroundColor(.blue)
                                    .frame(width: 25)
                                Text("Bottles/Bags/Cups: \(viewModel.footprintData.plasticBottlesBagsCups)")
                            }
                            Slider(value: Binding(
                                get: { Double(viewModel.footprintData.plasticBottlesBagsCups) },
                                set: { viewModel.footprintData.plasticBottlesBagsCups = Int($0) }
                            ), in: 0...20, step: 1)
                            .accentColor(.green)
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Image(systemName: "fork.knife.circle.fill")
                                    .foregroundColor(.gray)
                                    .frame(width: 25)
                                Text("Utensils: \(viewModel.footprintData.plasticUtensils)")
                            }
                            Slider(value: Binding(
                                get: { Double(viewModel.footprintData.plasticUtensils) },
                                set: { viewModel.footprintData.plasticUtensils = Int($0) }
                            ), in: 0...30, step: 1)
                            .accentColor(.teal)
                        }
                    }
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(15)
                    
                    // Water Usage Section
                    VStack(alignment: .leading, spacing: 15) {
                        Label("Water Usage", systemImage: "drop.fill")
                            .font(.headline)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Image(systemName: "shower.fill")
                                    .foregroundColor(.cyan)
                                    .frame(width: 25)
                                Text("Shower time: \(Int(viewModel.footprintData.showerMinutes)) minutes")
                            }
                            Slider(value: $viewModel.footprintData.showerMinutes, in: 0...30, step: 1)
                                .accentColor(.teal)
                        }
                    }
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(15)
                    
                    // Calculate Button
                    Button(action: {
                        viewModel.calculateFootprint()
                        showingResults = true
                    }) {
                        HStack {
                            Image(systemName: "leaf.circle.fill")
                            Text("Calculate My Footprint")
                                .font(.headline)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            LinearGradient(
                                colors: [Color.green, Color.teal],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .foregroundColor(.white)
                        .cornerRadius(15)
                    }
                    
                    Spacer(minLength: 20)
                }
                .padding()
            }
            .navigationTitle("Carbon Calculator")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Reset") {
                        viewModel.clearFootprintData()
                        numberOfMeals = 3
                        meatPercentage = 0.3
                    }
                }
            }
            .sheet(isPresented: $showingResults) {
                if let result = viewModel.currentResult {
                    ResultsView(result: result, viewModel: viewModel)
                }
            }
        }
        .onAppear {
            viewModel.footprintData.totalFoodKg = numberOfMeals * CarbonFootprintData.averageMealWeight
            viewModel.footprintData.meatKg = viewModel.footprintData.totalFoodKg * meatPercentage
        }
    }
}
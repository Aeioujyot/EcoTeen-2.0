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
    @Environment(\.horizontalSizeClass) var horizontalSizeClass
    
    var body: some View {
        NavigationView {
            ScrollView {
                if UIDevice.current.userInterfaceIdiom == .pad && horizontalSizeClass == .regular {
                    // iPad layout with adaptive columns based on width
                    iPadLayout
                        .padding(.horizontal, 20)
                } else {
                    // iPhone layout or iPad compact width
                    iPhoneLayout
                }
            }
            .navigationTitle("Carbon Calculator")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Reset") {
                        viewModel.clearFootprintData()
                        numberOfMeals = 3
                        meatPercentage = 0.3
                    }
                }
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
        .sheet(isPresented: $showingResults) {
            if let result = viewModel.currentResult {
                ResultsView(result: result, viewModel: viewModel)
            }
        }
        .onAppear {
            viewModel.footprintData.totalFoodKg = numberOfMeals * CarbonFootprintData.averageMealWeight
            viewModel.footprintData.meatKg = viewModel.footprintData.totalFoodKg * meatPercentage
        }
    }
    
    var iPhoneLayout: some View {
        VStack(spacing: 20) {
            allSections
        }
        .padding()
    }
    
    var iPadLayout: some View {
        VStack(spacing: 30) {
            HStack(alignment: .top, spacing: 20) {
                VStack(spacing: 20) {
                    travelSection
                    digitalSection
                }
                .frame(maxWidth: .infinity)
                
                VStack(spacing: 20) {
                    dietSection
                    plasticSection
                }
                .frame(maxWidth: .infinity)
            }
            
            HStack(alignment: .top, spacing: 20) {
                waterSection
                    .frame(maxWidth: .infinity)
                
                VStack {
                    Spacer()
                    calculateButton
                    Spacer()
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.vertical)
    }
    
    var allSections: some View {
        Group {
            travelSection
            digitalSection
            dietSection
            plasticSection
            waterSection
            calculateButton
            Spacer(minLength: 20)
        }
    }
    
    var travelSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Label("Travel", systemImage: "car.fill")
                .font(.headline)
                .foregroundColor(Color("PrimaryText"))
            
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
        .background(Color("CardBackground"))
        .cornerRadius(15)
    }
    
    var digitalSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Label("Digital Usage", systemImage: "iphone")
                .font(.headline)
                .foregroundColor(Color("PrimaryText"))
            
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
        .background(Color("CardBackground"))
        .cornerRadius(15)
    }
    
    var dietSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Label("Diet", systemImage: "fork.knife")
                .font(.headline)
                .foregroundColor(Color("PrimaryText"))
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "fork.knife.circle.fill")
                        .foregroundColor(.orange)
                        .frame(width: 25)
                    Text("Number of meals: \(Int(numberOfMeals))")
                }
                Slider(value: $numberOfMeals, in: 1...5, step: 1)
                    .accentColor(.teal)
                    .onChange(of: numberOfMeals) { newValue in
                        viewModel.footprintData.totalFoodKg = newValue * CarbonFootprintData.averageMealWeight
                        viewModel.footprintData.meatKg = viewModel.footprintData.totalFoodKg * meatPercentage
                    }
            }
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "hare.fill")
                        .foregroundColor(.brown)
                        .frame(width: 25)
                    Text("Meat: \(Int(meatPercentage * 100))% of meals")
                }
                Slider(value: $meatPercentage, in: 0...1, step: 0.1)
                    .accentColor(.green)
                    .onChange(of: meatPercentage) { newValue in
                        viewModel.footprintData.meatKg = viewModel.footprintData.totalFoodKg * newValue
                    }
            }
        }
        .padding()
        .background(Color("CardBackground"))
        .cornerRadius(15)
    }
    
    var plasticSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Label("Plastic Usage", systemImage: "trash.fill")
                .font(.headline)
                .foregroundColor(Color("PrimaryText"))
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "waterbottle.fill")
                        .foregroundColor(.red)
                        .frame(width: 25)
                    Text("Plastic items: \(viewModel.footprintData.plasticBottlesBagsCups)")
                }
                Slider(value: .init(
                    get: { Double(viewModel.footprintData.plasticBottlesBagsCups) },
                    set: { viewModel.footprintData.plasticBottlesBagsCups = Int($0) }
                ), in: 0...20, step: 1)
                    .accentColor(.teal)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "fork.knife.circle")
                        .foregroundColor(.orange)
                        .frame(width: 25)
                    Text("Plastic utensils: \(viewModel.footprintData.plasticUtensils)")
                }
                Slider(value: .init(
                    get: { Double(viewModel.footprintData.plasticUtensils) },
                    set: { viewModel.footprintData.plasticUtensils = Int($0) }
                ), in: 0...30, step: 1)
                    .accentColor(.green)
            }
        }
        .padding()
        .background(Color("CardBackground"))
        .cornerRadius(15)
    }
    
    var waterSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Label("Water Usage", systemImage: "drop.fill")
                .font(.headline)
                .foregroundColor(Color("PrimaryText"))
            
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
        .background(Color("CardBackground"))
        .cornerRadius(15)
    }
    
    var calculateButton: some View {
        Button(action: {
            viewModel.calculateFootprint()
            showingResults = true
        }) {
            HStack {
                Image(systemName: "leaf.arrow.circlepath")
                Text("Calculate My Footprint")
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [Color.green, Color.teal]),
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .foregroundColor(.white)
            .cornerRadius(15)
        }
    }
}

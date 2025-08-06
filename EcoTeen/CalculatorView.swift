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
    @State private var showingDatePicker = false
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
                        // Reset to today and clear all data
                        viewModel.selectedDate = Date()
                        viewModel.clearFootprintData()
                        viewModel.currentResult = nil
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
            // Load existing data for today (default) or clear form
            viewModel.loadDataForSelectedDate()
            
            // Set up meal values based on loaded data or defaults
            if let footprintData = viewModel.currentResult?.footprintData {
                numberOfMeals = footprintData.totalFoodKg / CarbonFootprintData.averageMealWeight
                meatPercentage = footprintData.totalFoodKg > 0 ? footprintData.meatKg / footprintData.totalFoodKg : 0.3
            } else {
                viewModel.footprintData.totalFoodKg = numberOfMeals * CarbonFootprintData.averageMealWeight
                viewModel.footprintData.meatKg = viewModel.footprintData.totalFoodKg * meatPercentage
            }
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
            // Date section spans full width
            dateSection
            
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
            
            waterSection
            
            // Center the calculate button
            HStack {
                Spacer()
                calculateButton
                    .frame(maxWidth: UIDevice.current.userInterfaceIdiom == .pad ? 400 : .infinity)
                Spacer()
            }
            .padding(.top)
            
            // Emission sources section spans full width
            emissionSourcesSection
        }
        .padding(.vertical)
    }
    
    var allSections: some View {
        Group {
            dateSection
            travelSection
            digitalSection
            dietSection
            plasticSection
            waterSection
            calculateButton
            emissionSourcesSection
            Spacer(minLength: 20)
        }
    }
    
    var travelSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Label("Travel", systemImage: "car.fill")
                .font(.system(size: DeviceScale.headlineSize, weight: .semibold))
                .foregroundColor(Color("PrimaryText"))
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "car.fill")
                        .foregroundColor(.blue)
                        .frame(width: DeviceScale.isPad ? 35 : 25)
                    Text("Miles traveled by gas powered car: \(Int(viewModel.footprintData.carMiles))")
                        .font(.system(size: DeviceScale.bodySize))
                }
                Slider(value: $viewModel.footprintData.carMiles, in: 0...200, step: 1)
                    .accentColor(.green)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "bus.fill")
                        .foregroundColor(.green)
                        .frame(width: DeviceScale.isPad ? 35 : 25)
                    Text("Miles by bus: \(Int(viewModel.footprintData.busMiles))")
                        .font(.system(size: DeviceScale.bodySize))
                }
                Slider(value: $viewModel.footprintData.busMiles, in: 0...30, step: 1)
                    .accentColor(.teal)
            }
        }
        .padding(DeviceScale.mediumPadding)
        .background(Color("CardBackground"))
        .cornerRadius(DeviceScale.isPad ? 20 : 15)
    }
    
    var digitalSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Label("Digital Usage", systemImage: "iphone")
                .font(.system(size: DeviceScale.headlineSize, weight: .semibold))
                .foregroundColor(Color("PrimaryText"))
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "iphone")
                        .foregroundColor(.purple)
                        .frame(width: DeviceScale.isPad ? 35 : 25)
                    Text("Screen time: \(Int(viewModel.footprintData.screenTimeHours)) hours")
                        .font(.system(size: DeviceScale.bodySize))
                }
                Slider(value: $viewModel.footprintData.screenTimeHours, in: 0...24, step: 1)
                    .accentColor(.green)
            }
        }
        .padding(DeviceScale.mediumPadding)
        .background(Color("CardBackground"))
        .cornerRadius(DeviceScale.isPad ? 20 : 15)
    }
    
    var dietSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Label("Diet", systemImage: "fork.knife")
                .font(.system(size: DeviceScale.headlineSize, weight: .semibold))
                .foregroundColor(Color("PrimaryText"))
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "fork.knife.circle.fill")
                        .foregroundColor(.orange)
                        .frame(width: DeviceScale.isPad ? 35 : 25)
                    Text("Number of meals: \(Int(numberOfMeals))")
                        .font(.system(size: DeviceScale.bodySize))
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
                        .frame(width: DeviceScale.isPad ? 35 : 25)
                    Text("Meat: \(Int(meatPercentage * 100))% of meals")
                        .font(.system(size: DeviceScale.bodySize))
                }
                Slider(value: $meatPercentage, in: 0...1, step: 0.1)
                    .accentColor(.green)
                    .onChange(of: meatPercentage) { newValue in
                        viewModel.footprintData.meatKg = viewModel.footprintData.totalFoodKg * newValue
                    }
            }
        }
        .padding(DeviceScale.mediumPadding)
        .background(Color("CardBackground"))
        .cornerRadius(DeviceScale.isPad ? 20 : 15)
    }
    
    var plasticSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Label("Plastic Usage", systemImage: "trash.fill")
                .font(.system(size: DeviceScale.headlineSize, weight: .semibold))
                .foregroundColor(Color("PrimaryText"))
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "waterbottle.fill")
                        .foregroundColor(.red)
                        .frame(width: DeviceScale.isPad ? 35 : 25)
                    Text("Plastic items: \(viewModel.footprintData.plasticBottlesBagsCups)")
                        .font(.system(size: DeviceScale.bodySize))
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
                        .frame(width: DeviceScale.isPad ? 35 : 25)
                    Text("Plastic utensils: \(viewModel.footprintData.plasticUtensils)")
                        .font(.system(size: DeviceScale.bodySize))
                }
                Slider(value: .init(
                    get: { Double(viewModel.footprintData.plasticUtensils) },
                    set: { viewModel.footprintData.plasticUtensils = Int($0) }
                ), in: 0...30, step: 1)
                    .accentColor(.green)
            }
        }
        .padding(DeviceScale.mediumPadding)
        .background(Color("CardBackground"))
        .cornerRadius(DeviceScale.isPad ? 20 : 15)
    }
    
    var waterSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Label("Water Usage", systemImage: "drop.fill")
                .font(.system(size: DeviceScale.headlineSize, weight: .semibold))
                .foregroundColor(Color("PrimaryText"))
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "shower.fill")
                        .foregroundColor(.cyan)
                        .frame(width: DeviceScale.isPad ? 35 : 25)
                    Text("Shower time: \(Int(viewModel.footprintData.showerMinutes)) minutes")
                        .font(.system(size: DeviceScale.bodySize))
                }
                Slider(value: $viewModel.footprintData.showerMinutes, in: 0...60, step: 1)
                    .accentColor(.teal)
            }
        }
        .padding(DeviceScale.mediumPadding)
        .background(Color("CardBackground"))
        .cornerRadius(DeviceScale.isPad ? 20 : 15)
    }
    
    var calculateButton: some View {
        Button(action: {
            viewModel.calculateFootprint()
            showingResults = true
        }) {
            HStack {
                Image(systemName: "leaf.arrow.circlepath")
                VStack(alignment: .leading, spacing: 2) {
                    Text("Calculate My Footprint")
                        .font(.system(size: DeviceScale.bodySize, weight: .semibold))
                    
                    if !Calendar.current.isDateInToday(viewModel.selectedDate) {
                        Text("for \(shortDateFormatter.string(from: viewModel.selectedDate))")
                            .font(.system(size: DeviceScale.captionSize))
                            .opacity(0.9)
                    }
                }
                .multilineTextAlignment(.leading)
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
    
    var dateSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Label("Date", systemImage: "calendar")
                .font(.system(size: DeviceScale.headlineSize, weight: .semibold))
                .foregroundColor(Color("PrimaryText"))
            
            HStack {
                Button(action: {
                    showingDatePicker = true
                }) {
                    HStack {
                        Image(systemName: "calendar")
                            .foregroundColor(.blue)
                            .frame(width: DeviceScale.isPad ? 35 : 25)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Logging for:")
                                .font(.system(size: DeviceScale.captionSize))
                                .foregroundColor(.secondary)
                            Text(dateFormatter.string(from: viewModel.selectedDate))
                                .font(.system(size: DeviceScale.bodySize))
                                .fontWeight(.medium)
                                .foregroundColor(Color("PrimaryText"))
                        }
                        
                        Spacer()
                        
                        if viewModel.hasDataForSelectedDate() {
                            Label("Has Data", systemImage: "checkmark.circle.fill")
                                .font(.system(size: DeviceScale.captionSize))
                                .foregroundColor(.green)
                        }
                        
                        Image(systemName: "chevron.right")
                            .foregroundColor(.secondary)
                            .font(.system(size: DeviceScale.captionSize))
                    }
                    .padding()
                    .background(Color("CardBackground").opacity(0.7))
                    .cornerRadius(12)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(DeviceScale.mediumPadding)
        .background(Color("CardBackground"))
        .cornerRadius(DeviceScale.isPad ? 20 : 15)
        .sheet(isPresented: $showingDatePicker) {
            DatePickerSheet(selectedDate: $viewModel.selectedDate, onDateChanged: {
                // Load existing data for the new date or clear form
                viewModel.loadDataForSelectedDate()
                // Update meal settings if loading existing data
                if let footprintData = viewModel.currentResult?.footprintData {
                    numberOfMeals = footprintData.totalFoodKg / CarbonFootprintData.averageMealWeight
                    meatPercentage = footprintData.totalFoodKg > 0 ? footprintData.meatKg / footprintData.totalFoodKg : 0.3
                } else {
                    numberOfMeals = 3
                    meatPercentage = 0.3
                }
            })
        }
    }
    
    var emissionSourcesSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Label("Emission Factors", systemImage: "flask.fill")
                .font(.system(size: DeviceScale.headlineSize, weight: .semibold))
                .foregroundColor(Color("PrimaryText"))
            
            VStack(alignment: .leading, spacing: 8) {
                Group {
                    Text("• Car: 0.41 kg CO₂/mile (EPA - avg gasoline car ~22mpg)")
                    Text("• Bus: 0.18 kg CO₂/mile (EPA - city bus ~28% occupancy)")
                    Text("• Screen time: 0.02 kg CO₂/hour (IEA, US EIA - 60W device)")
                    Text("• Meals: 1.6 kg CO₂/meal (Our World in Data - ≈4.7kg/day÷3)")
                    Text("• Meat meals: +2.0 kg CO₂ vs vegetarian (varies by meat type)")
                }
                Group {
                    Text("• Plastic items: 0.055 kg CO₂/item (LCA studies - 0.03-0.08kg)")
                    Text("• Plastic utensils: 0.02 kg CO₂/utensil (LCA - ~5g cutlery)")
                    Text("• Shower: 0.11 kg CO₂/minute (US DOE - hot water 2.1kWh/10min)")
                }
            }
            .font(.system(size: DeviceScale.captionSize))
            .foregroundColor(.secondary)
        }
        .padding()
        .background(Color("CardBackground").opacity(0.5))
        .cornerRadius(15)
    }
    
    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }
    
    private var shortDateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .none
        return formatter
    }
}

struct DatePickerSheet: View {
    @Binding var selectedDate: Date
    let onDateChanged: () -> Void
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("Select Date")
                    .font(.system(size: DeviceScale.largeTitleSize, weight: .bold))
                    .padding(.top)
                
                Text("Choose the date you want to log your carbon footprint for")
                    .font(.system(size: DeviceScale.bodySize))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
                DatePicker(
                    "Date",
                    selection: $selectedDate,
                    in: ...Date(), // Can't select future dates
                    displayedComponents: .date
                )
                .datePickerStyle(WheelDatePickerStyle())
                .padding()
                
                Spacer()
                
                Button("Done") {
                    onDateChanged()
                    presentationMode.wrappedValue.dismiss()
                }
                .font(.system(size: DeviceScale.headlineSize, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [Color.green, Color.teal]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(15)
                .padding(.horizontal)
                .padding(.bottom)
            }
            .navigationBarItems(trailing: Button("Cancel") {
                presentationMode.wrappedValue.dismiss()
            })
        }
    }
}

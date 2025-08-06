//
//  HistoryView.swift
//  EcoTeen
//
//  Created by Abhijyot Chadha on 8/1/25.
//

import SwiftUI
import Charts

struct HistoryView: View {
    @EnvironmentObject var viewModel: CarbonFootprintViewModel
    @State private var selectedView = 0
    @State private var selectedTimeRange = 30
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                Picker("View Type", selection: $selectedView) {
                    Text("List").tag(0)
                    Text("Graph").tag(1)
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding(DeviceScale.mediumPadding)
                
                if selectedView == 0 {
                    HistoryListView()
                } else {
                    HistoryGraphView(timeRange: selectedTimeRange)
                }
            }
            .navigationTitle("History")
            .toolbar {
                if selectedView == 1 {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Menu {
                            Button("7 Days") { selectedTimeRange = 7 }
                            Button("30 Days") { selectedTimeRange = 30 }
                            Button("90 Days") { selectedTimeRange = 90 }
                        } label: {
                            Text("\(selectedTimeRange) Days")
                        }
                    }
                }
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

struct HistoryListView: View {
    @EnvironmentObject var viewModel: CarbonFootprintViewModel
    
    var groupedResults: [(key: String, value: [CarbonFootprintResult])] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: viewModel.savedResults.sorted { $0.date > $1.date }) { result in
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "MMMM yyyy"
            return dateFormatter.string(from: result.date)
        }
        return grouped.sorted { $0.key > $1.key }
    }
    
    var body: some View {
        if viewModel.savedResults.isEmpty {
            VStack(spacing: 20) {
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .font(.system(size: DeviceScale.isPad ? 90 : 60))
                    .foregroundColor(.gray)
                Text("No history yet")
                    .font(.system(size: DeviceScale.titleSize, weight: .semibold))
                    .foregroundColor(Color("SecondaryText"))
                Text("Start tracking your carbon footprint to see trends over time")
                    .font(.system(size: DeviceScale.bodySize))
                    .foregroundColor(Color("SecondaryText"))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            .padding(DeviceScale.mediumPadding)
        } else {
            List {
                ForEach(groupedResults, id: \.key) { month, results in
                    Section(header: Text(month)) {
                        ForEach(results, id: \.id) { result in
                            HistoryRowView(result: result)
                        }
                    }
                }
            }
        }
    }
}

struct HistoryRowView: View {
    let result: CarbonFootprintResult
    @EnvironmentObject var viewModel: CarbonFootprintViewModel
    
    var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading) {
                    Text(dateFormatter.string(from: result.date))
                        .font(.system(size: DeviceScale.headlineSize, weight: .semibold))
                    Text("\(result.dailyEmissions, specifier: "%.1f") kg CO₂")
                        .font(.system(size: DeviceScale.bodySize))
                        .foregroundColor(viewModel.getEmissionColor(for: result.dailyEmissions))
                }
                
                Spacer()
                
                Text(result.impactLevel)
                    .font(.system(size: DeviceScale.captionSize))
                    .padding(.horizontal, DeviceScale.isPad ? 18 : 12)
                    .padding(.vertical, DeviceScale.isPad ? 9 : 6)
                    .background(backgroundColorForImpact(result.impactLevel))
                    .foregroundColor(.white)
                    .cornerRadius(15)
            }
            
            HStack(spacing: 15) {
                CategoryIcon(icon: "car.fill", value: result.travelPercentage, color: .blue)
                CategoryIcon(icon: "iphone", value: result.digitalPercentage, color: .purple)
                CategoryIcon(icon: "fork.knife", value: result.dietPercentage, color: .orange)
                CategoryIcon(icon: "trash.fill", value: result.plasticPercentage, color: .red)
                CategoryIcon(icon: "drop.fill", value: result.waterPercentage, color: .cyan)
            }
        }
        .padding(.vertical, 4)
    }
    
    func backgroundColorForImpact(_ impact: String) -> Color {
        switch impact {
        case "Excellent":
            return .green
        case "Good":
            return .blue
        case "Average":
            return .orange
        case "High":
            return .red
        default:
            return .purple
        }
    }
}

struct CategoryIcon: View {
    let icon: String
    let value: Double
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: DeviceScale.isPad ? 30 : 20))
                .foregroundColor(color)
            Text("\(Int(value))%")
                .font(.system(size: DeviceScale.isPad ? 14 : 11))
                .foregroundColor(Color("SecondaryText"))
        }
    }
}

struct HistoryGraphView: View {
    @EnvironmentObject var viewModel: CarbonFootprintViewModel
    let timeRange: Int
    
    var chartData: [(date: Date, emissions: Double)] {
        viewModel.getDailyAverages().filter { dataPoint in
            let calendar = Calendar.current
            let startDate = calendar.date(byAdding: .day, value: -timeRange, to: Date()) ?? Date()
            return dataPoint.date >= startDate
        }
    }
    
    var monthlyAverage: Double {
        viewModel.getMonthlyAverage()
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Monthly Average")
                        .font(.system(size: DeviceScale.headlineSize, weight: .semibold))
                    HStack(alignment: .bottom, spacing: 5) {
                        Text("\(monthlyAverage, specifier: "%.1f")")
                            .font(.system(size: DeviceScale.isPad ? 52 : 34, weight: .bold))
                            .foregroundColor(viewModel.getEmissionColor(for: monthlyAverage))
                        Text("kg CO₂/day")
                            .font(.system(size: DeviceScale.bodySize))
                            .foregroundColor(Color("SecondaryText"))
                            .padding(.bottom, 5)
                    }
                }
                .padding(DeviceScale.mediumPadding)
                .background(Color("CardBackground"))
                .cornerRadius(DeviceScale.isPad ? 20 : 15)
                
                if !chartData.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Daily Trends")
                            .font(.system(size: DeviceScale.headlineSize, weight: .semibold))
                            .padding(.horizontal)
                        
                        Chart(chartData, id: \.date) { dataPoint in
                            LineMark(
                                x: .value("Date", dataPoint.date),
                                y: .value("Emissions", dataPoint.emissions)
                            )
                            .foregroundStyle(.green)
                            .interpolationMethod(.catmullRom)
                            
                            AreaMark(
                                x: .value("Date", dataPoint.date),
                                y: .value("Emissions", dataPoint.emissions)
                            )
                            .foregroundStyle(.green.opacity(0.1))
                            .interpolationMethod(.catmullRom)
                            
                            PointMark(
                                x: .value("Date", dataPoint.date),
                                y: .value("Emissions", dataPoint.emissions)
                            )
                            .foregroundStyle(.green)
                        }
                        .frame(height: DeviceScale.isPad ? 375 : 250)
                        .padding(DeviceScale.mediumPadding)
                        .chartYAxisLabel("kg CO₂", position: .leading)
                        .chartXAxis {
                            AxisMarks(values: .automatic(desiredCount: 5)) { value in
                                if let date = value.as(Date.self) {
                                    AxisValueLabel {
                                        Text(date, format: .dateTime.month().day())
                                    }
                                }
                                AxisGridLine()
                                AxisTick()
                            }
                        }
                    }
                    .background(Color("CardBackground"))
                    .cornerRadius(DeviceScale.isPad ? 20 : 15)
                    
                    CategoryBreakdownChart()
                        .padding(.top)
                }
            }
            .padding(DeviceScale.mediumPadding)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

struct CategoryBreakdownChart: View {
    @EnvironmentObject var viewModel: CarbonFootprintViewModel
    
    var categoryAverages: [(category: String, value: Double, color: Color)] {
        let results = viewModel.getResultsForLastDays(30)
        guard !results.isEmpty else { return [] }
        
        let count = Double(results.count)
        let travel = results.reduce(0) { $0 + $1.footprintData.travelEmissions } / count
        let digital = results.reduce(0) { $0 + $1.footprintData.digitalEmissions } / count
        let diet = results.reduce(0) { $0 + $1.footprintData.dietEmissions } / count
        let plastic = results.reduce(0) { $0 + $1.footprintData.plasticEmissions } / count
        let water = results.reduce(0) { $0 + $1.footprintData.waterEmissions } / count
        
        return [
            ("Travel", travel, .blue),
            ("Digital", digital, .purple),
            ("Diet", diet, .orange),
            ("Plastic", plastic, .red),
            ("Water", water, .cyan)
        ]
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Category Breakdown (30-day avg)")
                .font(.system(size: DeviceScale.headlineSize, weight: .semibold))
            
            Chart(categoryAverages, id: \.category) { item in
                BarMark(
                    x: .value("Emissions", item.value),
                    y: .value("Category", item.category)
                )
                .foregroundStyle(item.color)
                .annotation(position: .trailing) {
                    Text("\(item.value, specifier: "%.2f")")
                        .font(.system(size: DeviceScale.captionSize))
                        .foregroundColor(Color("SecondaryText"))
                }
            }
            .frame(height: DeviceScale.isPad ? 300 : 200)
            .chartXAxisLabel("kg CO₂/day")
        }
        .padding(DeviceScale.mediumPadding)
        .background(Color("CardBackground"))
        .cornerRadius(DeviceScale.isPad ? 20 : 15)
    }
}
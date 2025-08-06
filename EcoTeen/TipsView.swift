//
//  TipsView.swift
//  EcoTeen
//
//  Created by Abhijyot Chadha on 8/1/25.
//

import SwiftUI

struct TipsView: View {
    @State private var selectedCategory = "All"
    @Environment(\.horizontalSizeClass) var horizontalSizeClass
    let categories = ["All", "Transport", "Food", "Energy", "Shopping", "Digital"]
    
    let tips = [
        // Transport Tips
        EcoTip(category: "Transport", title: "Walk or Bike to School", description: "If you live close enough, walking or biking produces zero emissions and keeps you fit! Plus, you'll save money on gas.", icon: "bicycle"),
        EcoTip(category: "Transport", title: "Carpool with Friends", description: "Share rides to school or activities. It's more fun and cuts emissions by up to 75% when you ride with 3 friends!", icon: "car.2"),
        EcoTip(category: "Transport", title: "Use Public Transport", description: "Buses and trains are much more efficient than individual cars, reducing emissions by up to 80%", icon: "bus"),
        EcoTip(category: "Transport", title: "Plan Your Trips", description: "Combine errands into one trip instead of making multiple separate trips to save fuel", icon: "map"),
        EcoTip(category: "Transport", title: "Advocate for School Buses", description: "Encourage your school to use electric or hybrid buses for student transportation", icon: "bus.doubledecker"),
        
        // Food Tips
        EcoTip(category: "Food", title: "Try Meatless Mondays", description: "Going vegetarian just one day a week can save 100kg of CO₂ per year - that's like not driving for 250 miles!", icon: "leaf"),
        EcoTip(category: "Food", title: "Pack Your Lunch", description: "Avoid takeout containers and reduce waste by bringing reusable containers. You'll also eat healthier!", icon: "takeoutbag.and.cup.and.straw"),
        EcoTip(category: "Food", title: "Eat Local & Seasonal", description: "Food that travels less distance means less transportation emissions. Visit farmers markets!", icon: "cart"),
        EcoTip(category: "Food", title: "Start a School Garden", description: "Growing your own vegetables reduces emissions and teaches valuable skills", icon: "leaf.arrow.circlepath"),
        EcoTip(category: "Food", title: "Choose Plant-Based Milk", description: "Oat, soy, or almond milk has 70% less carbon footprint than dairy milk", icon: "cup.and.saucer"),
        EcoTip(category: "Food", title: "Reduce Food Waste", description: "Plan meals, save leftovers, and compost scraps. Food waste in landfills produces methane", icon: "trash.slash"),
        
        // Energy Tips
        EcoTip(category: "Energy", title: "Unplug Chargers", description: "Phone and laptop chargers use energy even when not charging - unplug to save up to 10% on electricity", icon: "battery.100.bolt"),
        EcoTip(category: "Energy", title: "Take Shorter Showers", description: "Cutting shower time by 2 minutes saves water and energy. Use a timer to track yourself!", icon: "drop"),
        EcoTip(category: "Energy", title: "Turn Off Lights", description: "Make it a habit to turn off lights when leaving a room. LED bulbs use 75% less energy too!", icon: "lightbulb"),
        EcoTip(category: "Energy", title: "Use Natural Light", description: "Open curtains during the day instead of turning on lights", icon: "sun.max"),
        EcoTip(category: "Energy", title: "Adjust Your Thermostat", description: "Lower heating by 2°F in winter and raise AC by 2°F in summer to save significant energy", icon: "thermometer"),
        EcoTip(category: "Energy", title: "Air Dry Clothes", description: "Skip the dryer when possible - air drying saves energy and makes clothes last longer", icon: "wind"),
        
        // Shopping Tips
        EcoTip(category: "Shopping", title: "Buy Second-Hand", description: "Thrift shopping is trendy and reduces manufacturing emissions by up to 82%", icon: "bag"),
        EcoTip(category: "Shopping", title: "Use a Reusable Water Bottle", description: "Avoid single-use plastics and save money. One reusable bottle can replace 167 plastic bottles per year!", icon: "waterbottle"),
        EcoTip(category: "Shopping", title: "Repair, Don't Replace", description: "Fix broken items instead of buying new ones. Learn basic repair skills on YouTube!", icon: "wrench.and.screwdriver"),
        EcoTip(category: "Shopping", title: "Choose Quality Over Quantity", description: "Buy fewer, better-quality items that last longer instead of cheap disposable ones", icon: "star"),
        EcoTip(category: "Shopping", title: "Bring Reusable Bags", description: "Keep reusable bags in your backpack or car for spontaneous shopping trips", icon: "bag.circle"),
        EcoTip(category: "Shopping", title: "Support Eco-Friendly Brands", description: "Research and choose brands that prioritize sustainability and ethical practices", icon: "leaf.circle"),
        
        // Digital Tips (New Category)
        EcoTip(category: "Digital", title: "Stream Less, Download More", description: "Download content to watch offline instead of streaming repeatedly - saves data center energy", icon: "arrow.down.circle"),
        EcoTip(category: "Digital", title: "Use Eco-Friendly Search Engines", description: "Try Ecosia - they plant trees with their ad revenue!", icon: "magnifyingglass.circle"),
        EcoTip(category: "Digital", title: "Clean Your Email", description: "Delete old emails and unsubscribe from unnecessary lists. Storing emails uses energy!", icon: "envelope.badge"),
        EcoTip(category: "Digital", title: "Reduce Screen Brightness", description: "Lower screen brightness to save battery and reduce charging frequency", icon: "sun.min"),
        EcoTip(category: "Digital", title: "Use Power Saving Mode", description: "Enable power saving features on all your devices to reduce energy consumption", icon: "battery.25")
    ]
    
    var filteredTips: [EcoTip] {
        if selectedCategory == "All" {
            return tips
        }
        return tips.filter { $0.category == selectedCategory }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 15) {
                        ForEach(categories, id: \.self) { category in
                            CategoryChip(
                                title: category,
                                isSelected: selectedCategory == category,
                                action: { selectedCategory = category }
                            )
                        }
                    }
                    .padding(DeviceScale.mediumPadding)
                }
                
                ScrollView {
                    if UIDevice.current.userInterfaceIdiom == .pad {
                        // iPad layout with adaptive grid
                        let columns = horizontalSizeClass == .regular ? 
                            [GridItem(.flexible(), spacing: 15), GridItem(.flexible(), spacing: 15)] :
                            [GridItem(.flexible())]
                        
                        LazyVGrid(columns: columns, spacing: 15) {
                            ForEach(filteredTips) { tip in
                                TipCard(tip: tip)
                            }
                        }
                        .padding(DeviceScale.mediumPadding)
                    } else {
                        // iPhone layout with list
                        LazyVStack(spacing: 15) {
                            ForEach(filteredTips) { tip in
                                TipCard(tip: tip)
                            }
                        }
                        .padding(DeviceScale.mediumPadding)
                    }
                }
            }
            .navigationTitle("Eco Tips")
            .navigationBarTitleDisplayMode(DeviceScale.isPad ? .large : .automatic)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

struct EcoTip: Identifiable {
    let id = UUID()
    let category: String
    let title: String
    let description: String
    let icon: String
}

struct CategoryChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: DeviceScale.bodySize))
                .padding(.horizontal, DeviceScale.isPad ? 30 : 20)
                .padding(.vertical, DeviceScale.isPad ? 15 : 10)
                .background(isSelected ? Color.green : Color("CardBackground"))
                .foregroundColor(isSelected ? .white : Color("PrimaryText"))
                .cornerRadius(20)
        }
    }
}

struct TipCard: View {
    let tip: EcoTip
    @State private var isExpanded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: tip.icon)
                    .font(.system(size: DeviceScale.isPad ? 32 : 22))
                    .foregroundColor(.green)
                    .frame(width: DeviceScale.isPad ? 60 : 40)
                
                VStack(alignment: .leading, spacing: 5) {
                    Text(tip.title)
                        .font(.system(size: DeviceScale.headlineSize, weight: .semibold))
                    
                    Text(tip.category)
                        .font(.system(size: DeviceScale.captionSize))
                        .foregroundColor(Color("SecondaryText"))
                        .padding(.horizontal, DeviceScale.isPad ? 15 : 10)
                        .padding(.vertical, DeviceScale.isPad ? 4 : 2)
                        .background(Color.green.opacity(0.2))
                        .cornerRadius(DeviceScale.isPad ? 15 : 10)
                }
                
                Spacer()
                
                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                    .foregroundColor(.gray)
            }
            
            if isExpanded {
                Text(tip.description)
                    .font(.system(size: DeviceScale.bodySize))
                    .foregroundColor(Color("SecondaryText"))
                    .padding(.leading, DeviceScale.isPad ? 75 : 50)
                    .transition(.opacity)
            }
        }
        .padding(DeviceScale.mediumPadding)
        .background(Color("CardBackground"))
        .cornerRadius(DeviceScale.isPad ? 20 : 15)
        .onTapGesture {
            withAnimation(.spring()) {
                isExpanded.toggle()
            }
        }
    }
}
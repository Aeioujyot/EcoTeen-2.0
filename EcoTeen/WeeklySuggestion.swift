//
//  WeeklySuggestion.swift
//  EcoTeen
//
//  Created by Abhijyot Chadha on 8/1/25.
//

import Foundation
import SwiftUI

struct WeeklySuggestion {
    let id: Int
    let title: String
    let description: String
    let category: String
    let icon: String
    let color: Color
    let challenge: String
    let impact: String
}

class WeeklySuggestionManager: ObservableObject {
    @Published var currentSuggestion: WeeklySuggestion
    
    private let suggestions: [WeeklySuggestion] = [
        // Mixed categories for variety - easier and more teen-friendly
        WeeklySuggestion(id: 1, title: "Walk to School Week", description: "Try walking or biking to school instead of getting a ride", category: "Transport", icon: "figure.walk", color: .green, challenge: "Walk or bike 3 days", impact: "Save gas money"),
        WeeklySuggestion(id: 2, title: "Meatless Monday", description: "Skip meat on Mondays and try veggie options", category: "Food", icon: "leaf", color: .teal, challenge: "4 meatless Mondays", impact: "Save water & energy"),
        WeeklySuggestion(id: 3, title: "Unplug Challenge", description: "Unplug your phone charger when you're not using it", category: "Energy", icon: "power", color: .green, challenge: "Unplug chargers daily", impact: "Lower electric bill"),
        WeeklySuggestion(id: 4, title: "Reusable Water Bottle", description: "Bring your own water bottle instead of buying plastic ones", category: "Lifestyle", icon: "waterbottle", color: .teal, challenge: "Use bottle 5 days", impact: "Skip 5 plastic bottles"),
        WeeklySuggestion(id: 5, title: "Shorter Showers", description: "Try to keep your showers under 8 minutes", category: "Energy", icon: "timer", color: .green, challenge: "7 quick showers", impact: "Save hot water"),
        WeeklySuggestion(id: 6, title: "Carpool with Friends", description: "Share rides with friends to school or activities", category: "Transport", icon: "car.2", color: .teal, challenge: "Carpool twice", impact: "Split gas costs"),
        WeeklySuggestion(id: 7, title: "Pack Your Lunch", description: "Make lunch at home instead of buying packaged food", category: "Food", icon: "takeoutbag.and.cup.and.straw", color: .green, challenge: "Pack lunch 4 days", impact: "Less packaging waste"),
        WeeklySuggestion(id: 8, title: "Turn Off Lights", description: "Remember to turn off lights when you leave a room", category: "Energy", icon: "lightbulb", color: .teal, challenge: "Check lights daily", impact: "Save electricity"),
        WeeklySuggestion(id: 9, title: "Thrift Shopping", description: "Check out thrift stores before buying new clothes", category: "Lifestyle", icon: "bag", color: .green, challenge: "Buy 1 thrift item", impact: "Cheaper clothes"),
        WeeklySuggestion(id: 10, title: "Use the Bus", description: "Take public transport instead of asking for rides", category: "Transport", icon: "bus", color: .teal, challenge: "Take bus 3 times", impact: "Save on gas"),
        WeeklySuggestion(id: 11, title: "Skip the Straw", description: "Say no to plastic straws when you eat out", category: "Lifestyle", icon: "cup.and.saucer", color: .green, challenge: "No straws for 7 days", impact: "Avoid plastic waste"),
        WeeklySuggestion(id: 12, title: "Eat Local Snacks", description: "Choose snacks made in your area instead of imported ones", category: "Food", icon: "apple", color: .teal, challenge: "Buy local snacks", impact: "Support local business"),
        WeeklySuggestion(id: 13, title: "Screen Time Break", description: "Take breaks from your phone and computer", category: "Digital", icon: "iphone.slash", color: .green, challenge: "1 hour less daily", impact: "Save device battery"),
        WeeklySuggestion(id: 14, title: "Cold Water Wash", description: "Ask parents to wash clothes in cold water", category: "Energy", icon: "thermometer.snowflake", color: .teal, challenge: "Cold wash all week", impact: "Use less energy"),
        WeeklySuggestion(id: 15, title: "Bring Reusable Bags", description: "Bring your own bags when shopping", category: "Lifestyle", icon: "bag.circle", color: .green, challenge: "Use bags 3 times", impact: "Skip plastic bags"),
        WeeklySuggestion(id: 16, title: "Bike Around Town", description: "Use your bike for short trips around the neighborhood", category: "Transport", icon: "bicycle", color: .teal, challenge: "Bike 4 short trips", impact: "Zero gas used"),
        WeeklySuggestion(id: 17, title: "Try Plant Milk", description: "Try oat, almond, or soy milk instead of regular milk", category: "Food", icon: "cup.and.saucer", color: .green, challenge: "Try plant milk once", impact: "Use less water"),
        WeeklySuggestion(id: 18, title: "Air Dry Clothes", description: "Hang clothes to dry instead of using the dryer", category: "Energy", icon: "wind", color: .teal, challenge: "Air dry 2 loads", impact: "Save electricity"),
        WeeklySuggestion(id: 19, title: "Fix Instead of Toss", description: "Try to fix something broken before throwing it away", category: "Lifestyle", icon: "wrench.and.screwdriver", color: .green, challenge: "Fix 1 broken item", impact: "Save money"),
        WeeklySuggestion(id: 20, title: "Walk with Friends", description: "Meet up with friends for walks instead of hanging out inside", category: "Transport", icon: "figure.walk.motion", color: .teal, challenge: "3 walking hangouts", impact: "Get exercise too"),
        WeeklySuggestion(id: 21, title: "Leftover Challenge", description: "Make sure to eat all your leftovers", category: "Food", icon: "fork.knife", color: .green, challenge: "Finish all leftovers", impact: "Waste no food"),
        WeeklySuggestion(id: 22, title: "Unplug Electronics", description: "Unplug TV, gaming console when not using them", category: "Energy", icon: "tv", color: .teal, challenge: "Unplug 3 devices", impact: "Stop energy drain"),
        WeeklySuggestion(id: 23, title: "Digital Downloads", description: "Download movies/music instead of streaming repeatedly", category: "Digital", icon: "arrow.down.circle", color: .green, challenge: "Download 3 items", impact: "Use less internet"),
        WeeklySuggestion(id: 24, title: "Paperless Notes", description: "Use your phone for notes instead of paper", category: "Lifestyle", icon: "doc", color: .teal, challenge: "Digital notes only", impact: "Save paper"),
        WeeklySuggestion(id: 25, title: "Share Rides", description: "Ask siblings/friends to share rides to activities", category: "Transport", icon: "car", color: .green, challenge: "Share 3 rides", impact: "Use less gas"),
        WeeklySuggestion(id: 26, title: "Snack Smart", description: "Choose snacks with less packaging", category: "Food", icon: "takeoutbag.and.cup.and.straw", color: .teal, challenge: "Pick low-package snacks", impact: "Less trash"),
        WeeklySuggestion(id: 27, title: "Natural Light", description: "Use sunlight instead of turning on lights during the day", category: "Energy", icon: "sun.max", color: .green, challenge: "No daytime lights", impact: "Save electricity"),
        WeeklySuggestion(id: 28, title: "Reuse Containers", description: "Use old containers for storage instead of buying new ones", category: "Lifestyle", icon: "archivebox", color: .teal, challenge: "Reuse 2 containers", impact: "Avoid buying new"),
        WeeklySuggestion(id: 29, title: "Skateboard Week", description: "Use your skateboard or scooter for getting around", category: "Transport", icon: "scooter", color: .green, challenge: "Ride 5 times", impact: "No gas needed"),
        WeeklySuggestion(id: 30, title: "Water Bottle Refill", description: "Refill water bottles at fountains instead of buying new", category: "Food", icon: "drop", color: .teal, challenge: "Refill 5 times", impact: "Skip bottled water"),
        WeeklySuggestion(id: 31, title: "Phone Brightness", description: "Turn down your phone brightness to save battery", category: "Digital", icon: "sun.min", color: .green, challenge: "Lower brightness daily", impact: "Charge less often"),
        WeeklySuggestion(id: 32, title: "Layer Up", description: "Wear layers instead of turning up the heat", category: "Energy", icon: "thermometer", color: .teal, challenge: "Dress warm 5 days", impact: "Use less heating"),
        WeeklySuggestion(id: 33, title: "Donate Old Stuff", description: "Give away clothes/items you don't use anymore", category: "Lifestyle", icon: "gift", color: .green, challenge: "Donate 5 items", impact: "Help others reuse"),
        WeeklySuggestion(id: 34, title: "Walk to Nearby Places", description: "Walk to close places instead of getting rides", category: "Transport", icon: "figure.walk", color: .teal, challenge: "Walk to 3 places", impact: "Get some steps in"),
        WeeklySuggestion(id: 35, title: "Homemade Snacks", description: "Make snacks at home instead of buying packaged ones", category: "Food", icon: "oven", color: .green, challenge: "Make 2 snacks", impact: "Less plastic packaging"),
        WeeklySuggestion(id: 36, title: "Power Strips", description: "Use power strips to easily turn off multiple devices", category: "Energy", icon: "battery.0", color: .teal, challenge: "Use power strips", impact: "Stop standby power"),
        WeeklySuggestion(id: 37, title: "Borrow Instead of Buy", description: "Ask to borrow things instead of buying new", category: "Lifestyle", icon: "person.2", color: .green, challenge: "Borrow 1 item", impact: "Save money"),
        WeeklySuggestion(id: 38, title: "Group Hangouts", description: "Meet friends in groups so fewer cars are needed", category: "Transport", icon: "person.3", color: .teal, challenge: "2 group meetups", impact: "Share transportation"),
        WeeklySuggestion(id: 39, title: "Finish Your Plate", description: "Try to finish all the food on your plate", category: "Food", icon: "fork.knife", color: .green, challenge: "Clean plate daily", impact: "No food wasted"),
        WeeklySuggestion(id: 40, title: "Close Apps", description: "Close apps you're not using to save phone battery", category: "Digital", icon: "xmark.app", color: .teal, challenge: "Close unused apps", impact: "Battery lasts longer"),
        WeeklySuggestion(id: 41, title: "Fan Instead of AC", description: "Use a fan before turning on air conditioning", category: "Energy", icon: "fan", color: .green, challenge: "Try fan first", impact: "Use less electricity"),
        WeeklySuggestion(id: 42, title: "Swap with Friends", description: "Trade clothes/books with friends instead of buying", category: "Lifestyle", icon: "arrow.triangle.swap", color: .teal, challenge: "Swap 2 items", impact: "Get new stuff free"),
        WeeklySuggestion(id: 43, title: "Combine Errands", description: "Ask parents to combine trips instead of separate ones", category: "Transport", icon: "map", color: .green, challenge: "Combine 2 trips", impact: "Save gas"),
        WeeklySuggestion(id: 44, title: "Tap Water", description: "Drink tap water instead of bottled water", category: "Food", icon: "spigot", color: .teal, challenge: "Tap water all week", impact: "Skip plastic bottles"),
        WeeklySuggestion(id: 45, title: "Email Cleanup", description: "Delete old emails you don't need", category: "Digital", icon: "envelope.badge", color: .green, challenge: "Delete 50 emails", impact: "Free up server space"),
        WeeklySuggestion(id: 46, title: "Quick Showers", description: "Challenge yourself to shower in 5 minutes", category: "Energy", icon: "clock", color: .teal, challenge: "5-minute showers", impact: "Save hot water"),
        WeeklySuggestion(id: 47, title: "Use Both Sides", description: "Use both sides of paper when taking notes", category: "Lifestyle", icon: "doc.text", color: .green, challenge: "Use both sides", impact: "Use half the paper"),
        WeeklySuggestion(id: 48, title: "Ride Sharing", description: "Use rideshare apps instead of individual rides", category: "Transport", icon: "car.2.fill", color: .teal, challenge: "Share 2 rides", impact: "Split costs & emissions"),
        WeeklySuggestion(id: 49, title: "Local Food", description: "Try foods made in your state or region", category: "Food", icon: "location", color: .green, challenge: "Buy local food", impact: "Support nearby farms"),
        WeeklySuggestion(id: 50, title: "WiFi Over Data", description: "Use WiFi instead of mobile data when possible", category: "Digital", icon: "wifi", color: .teal, challenge: "Use WiFi daily", impact: "Save phone battery"),
        WeeklySuggestion(id: 51, title: "Sweater Weather", description: "Wear a sweater instead of turning up heat", category: "Energy", icon: "tshirt", color: .green, challenge: "Wear layers daily", impact: "Stay warm cheaply"),
        WeeklySuggestion(id: 52, title: "Gift Experiences", description: "Give experiences as gifts instead of physical items", category: "Lifestyle", icon: "ticket", color: .teal, challenge: "Plan 1 experience gift", impact: "Create memories")
    ]
    
    init() {
        self.currentSuggestion = WeeklySuggestionManager.getCurrentWeeklySuggestion(from: suggestions)
    }
    
    static func getCurrentWeeklySuggestion(from suggestions: [WeeklySuggestion]) -> WeeklySuggestion {
        // Calculate week number since January 1, 2024 at midnight UTC
        // This ensures perfect synchronization between iOS and Android
        let calendar = Calendar.current
        var dateComponents = DateComponents()
        dateComponents.year = 2024
        dateComponents.month = 1
        dateComponents.day = 1
        dateComponents.hour = 0
        dateComponents.minute = 0
        dateComponents.second = 0
        
        let referenceDate = calendar.date(from: dateComponents) ?? Date()
        let currentDate = Date()
        
        let daysSinceReference = calendar.dateComponents([.day], from: referenceDate, to: currentDate).day ?? 0
        let weeksSinceReference = daysSinceReference / 7
        
        // Use modulo to cycle through all suggestions (not hardcoded to 52)
        let suggestionIndex = weeksSinceReference % suggestions.count
        
        return suggestions[suggestionIndex]
    }
    
    func refreshSuggestion() {
        currentSuggestion = WeeklySuggestionManager.getCurrentWeeklySuggestion(from: suggestions)
    }
}
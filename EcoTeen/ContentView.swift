//
//  ContentView.swift
//  EcoTeen
//
//  Created by Abhijyot Chadha on 8/1/25.
//

import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0
    @StateObject private var viewModel = CarbonFootprintViewModel()
    @State private var showSplashScreen = true
    @Environment(\.horizontalSizeClass) var horizontalSizeClass
    @Environment(\.verticalSizeClass) var verticalSizeClass
    
    init(initialSelectedTab: Int = 0) {
        _selectedTab = State(initialValue: initialSelectedTab)
    }
    
    var body: some View {
        ZStack {
            if showSplashScreen {
                SplashScreenView()
                    .transition(.opacity)
            } else {
                if UIDevice.current.userInterfaceIdiom == .pad {
                    // iPad layout
                    iPadLayout
                } else {
                    // iPhone layout with tab bar
                    iPhoneLayout
                }
            }
        }
        .onAppear {
            // Hide splash screen after 2 seconds
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                showSplashScreen = false
            }
            
            // Listen for notification navigation
            NotificationCenter.default.addObserver(forName: .navigateToCalculator, object: nil, queue: .main) { _ in
                selectedTab = 1 // Calculator tab
            }
        }
    }
    
    var iPhoneLayout: some View {
        TabView(selection: $selectedTab) {
            HomeView(selectedTab: $selectedTab)
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)
            
            CalculatorView()
                .tabItem {
                    Label("Calculator", systemImage: "leaf.circle.fill")
                }
                .tag(1)
            
            HistoryView()
                .tabItem {
                    Label("History", systemImage: "chart.line.uptrend.xyaxis")
                }
                .tag(2)
            
            TipsView()
                .tabItem {
                    Label("Tips", systemImage: "lightbulb.fill")
                }
                .tag(3)
            
            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person.circle.fill")
                }
                .tag(4)
        }
        .accentColor(.green)
        .environmentObject(viewModel)
        .background(Color("BackgroundColor"))
    }
    
    var iPadLayout: some View {
        // Always use tab bar layout for iPad - like a bigger iPhone
        iPadTabBarLayout
    }
    
    var iPadTabBarLayout: some View {
        TabView(selection: $selectedTab) {
            HomeView(selectedTab: $selectedTab)
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)
            
            CalculatorView()
                .tabItem {
                    Label("Calculator", systemImage: "leaf.circle.fill")
                }
                .tag(1)
            
            HistoryView()
                .tabItem {
                    Label("History", systemImage: "chart.line.uptrend.xyaxis")
                }
                .tag(2)
            
            TipsView()
                .tabItem {
                    Label("Tips", systemImage: "lightbulb.fill")
                }
                .tag(3)
            
            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person.circle.fill")
                }
                .tag(4)
        }
        .accentColor(.green)
        .environmentObject(viewModel)
        .background(Color("BackgroundColor"))
    }
    
}

#Preview {
    ContentView()
}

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
    @Environment(\.horizontalSizeClass) var horizontalSizeClass
    @Environment(\.verticalSizeClass) var verticalSizeClass
    
    var body: some View {
        if UIDevice.current.userInterfaceIdiom == .pad {
            // iPad layout
            iPadLayout
        } else {
            // iPhone layout with tab bar
            iPhoneLayout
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
        Group {
            if verticalSizeClass == .regular && horizontalSizeClass == .regular {
                iPadSidebarLayout
            } else {
                iPadTabBarLayout
            }
        }
    }
    
    var iPadSidebarLayout: some View {
        NavigationSplitView {
            sidebarContent
        } detail: {
            detailContent
        }
        .navigationSplitViewStyle(.prominentDetail)
        .accentColor(.green)
        .environmentObject(viewModel)
        .background(Color("BackgroundColor"))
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
    
    var sidebarContent: some View {
        List {
            ForEach(0..<5) { index in
                sidebarButton(for: index)
            }
        }
        .navigationTitle("EcoTeen")
        .listStyle(SidebarListStyle())
        .frame(minWidth: 280, maxWidth: 320)
        .navigationBarTitleDisplayMode(.large)
    }
    
    func sidebarButton(for index: Int) -> some View {
        Button(action: { selectedTab = index }) {
            HStack {
                Image(systemName: tabIcon(for: index))
                    .frame(width: 30)
                Text(tabTitle(for: index))
                    .font(.body)
                Spacer()
            }
            .foregroundColor(selectedTab == index ? .white : .primary)
            .padding(.vertical, 8)
            .padding(.horizontal, 12)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .foregroundColor(selectedTab == index ? Color.green : Color.clear)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    var detailContent: some View {
        Group {
            switch selectedTab {
            case 0:
                HomeView(selectedTab: $selectedTab)
            case 1:
                CalculatorView()
            case 2:
                HistoryView()
            case 3:
                TipsView()
            case 4:
                ProfileView()
            default:
                HomeView(selectedTab: $selectedTab)
            }
        }
        .id(selectedTab)
    }
    
    func tabIcon(for index: Int) -> String {
        switch index {
        case 0: return "house.fill"
        case 1: return "leaf.circle.fill"
        case 2: return "chart.line.uptrend.xyaxis"
        case 3: return "lightbulb.fill"
        case 4: return "person.circle.fill"
        default: return "house.fill"
        }
    }
    
    func tabTitle(for index: Int) -> String {
        switch index {
        case 0: return "Home"
        case 1: return "Calculator"
        case 2: return "History"
        case 3: return "Tips"
        case 4: return "Profile"
        default: return "Home"
        }
    }
}

#Preview {
    ContentView()
}

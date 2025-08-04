//
//  EcoTeenApp.swift
//  EcoTeen
//
//  Created by Abhijyot Chadha on 8/1/25.
//

import SwiftUI

@main
struct EcoTeenApp: App {
    @StateObject private var notificationManager = NotificationManager.shared
    @AppStorage("preferredColorScheme") private var preferredColorScheme = 0
    
    var body: some Scene {
        WindowGroup {
            AuthenticationView()
                .onAppear {
                    // Request notification permissions and set up daily notifications
                    notificationManager.checkNotificationStatus()
                }
                .preferredColorScheme(getColorScheme())
        }
    }
    
    private func getColorScheme() -> ColorScheme? {
        switch preferredColorScheme {
        case 1:
            return .light
        case 2:
            return .dark
        default:
            return nil
        }
    }
}

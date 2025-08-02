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
    
    var body: some Scene {
        WindowGroup {
            AuthenticationView()
                .onAppear {
                    // Request notification permissions and set up daily notifications
                    notificationManager.checkNotificationStatus()
                }
        }
    }
}

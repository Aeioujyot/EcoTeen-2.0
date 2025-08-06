//
//  NotificationManager.swift
//  EcoTeen
//
//  Created by Abhijyot Chadha on 8/1/25.
//

import Foundation
import UserNotifications
import SwiftUI

class NotificationManager: ObservableObject {
    static let shared = NotificationManager()
    
    private let hasRequestedPermissionsKey = "hasRequestedNotificationPermissions"
    
    private init() {}
    
    func requestPermission() {
        // Mark that we've requested permissions
        UserDefaults.standard.set(true, forKey: hasRequestedPermissionsKey)
        
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if granted {
                print("Notification permission granted")
                self.scheduleDailyNotifications()
            } else {
                print("Notification permission denied")
            }
        }
    }
    
    func scheduleDailyNotifications() {
        // Remove any existing notifications first
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        
        // Schedule 8am "rise and shine" notification
        scheduleMorningNotification()
        
        // Schedule 6pm carbon footprint reminder
        scheduleEveningNotification()
    }
    
    private func scheduleMorningNotification() {
        let content = UNMutableNotificationContent()
        content.title = "🌅 Rise and Shine!"
        content.body = "Good morning! Ready to make today eco-friendly? Start with small green choices! 🌱"
        content.sound = .default
        content.badge = 1
        
        // Create trigger for 8:00 AM daily
        var dateComponents = DateComponents()
        dateComponents.hour = 8
        dateComponents.minute = 0
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        
        let request = UNNotificationRequest(
            identifier: "morning_notification",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling morning notification: \(error)")
            } else {
                print("Morning notification scheduled successfully")
            }
        }
    }
    
    private func scheduleEveningNotification() {
        let content = UNMutableNotificationContent()
        content.title = "🌿 Time to Track!"
        content.body = "How eco-friendly was your day? Log your carbon footprint and see your impact! 📊"
        content.sound = .default
        content.badge = 1
        content.userInfo = ["navigateTo": "calculator"]
        
        // Create trigger for 6:00 PM daily
        var dateComponents = DateComponents()
        dateComponents.hour = 18
        dateComponents.minute = 0
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        
        let request = UNNotificationRequest(
            identifier: "evening_notification",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling evening notification: \(error)")
            } else {
                print("Evening notification scheduled successfully")
            }
        }
    }
    
    func checkNotificationStatus() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                switch settings.authorizationStatus {
                case .authorized:
                    print("Notifications authorized")
                    self.scheduleDailyNotifications()
                case .denied:
                    print("Notifications denied")
                case .notDetermined:
                    // Only request permission if we haven't asked before
                    if !UserDefaults.standard.bool(forKey: self.hasRequestedPermissionsKey) {
                        self.requestPermission()
                    }
                case .provisional:
                    print("Notifications provisional")
                case .ephemeral:
                    print("Notifications ephemeral")
                @unknown default:
                    print("Unknown notification status")
                }
            }
        }
    }
    
    func getPendingNotifications() {
        UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
            print("Pending notifications: \(requests.count)")
            for request in requests {
                print("- \(request.identifier): \(request.content.title)")
            }
        }
    }
}
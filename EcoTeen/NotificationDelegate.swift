//
//  NotificationDelegate.swift
//  EcoTeen
//
//  Handles notification tap actions for navigation
//

import Foundation
import UserNotifications
import SwiftUI

class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate, ObservableObject {
    static let shared = NotificationDelegate()
    @Published var shouldNavigateToCalculator = false
    
    private override init() {}
    
    // Handle notification tap when app is in foreground
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.alert, .sound, .badge])
    }
    
    // Handle notification tap when app is in background or closed
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        let userInfo = response.notification.request.content.userInfo
        
        if let navigateTo = userInfo["navigateTo"] as? String, navigateTo == "calculator" {
            DispatchQueue.main.async {
                self.shouldNavigateToCalculator = true
                NotificationCenter.default.post(name: .navigateToCalculator, object: nil)
            }
        }
        
        completionHandler()
    }
}

extension Notification.Name {
    static let navigateToCalculator = Notification.Name("navigateToCalculator")
}
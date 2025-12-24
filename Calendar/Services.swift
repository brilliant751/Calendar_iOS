//
//  Services.swift
//  Calendar
//
//  Created by brilliant751 on 2025/12/22.
//

import Foundation
import UserNotifications

/// Manages scheduling and cancelling local reminders.
final class NotificationManager {
    static let shared = NotificationManager()
    private init() {}

    func requestAuthorization() async {
        do {
            _ = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            print("Notification authorization failed: \(error)")
        }
    }

    func scheduleReminder(for event: CalendarEvent) {
        guard let minutes = event.remindMinutesBefore else { return }
        let triggerDate = event.startDate.addingTimeInterval(TimeInterval(-minutes * 60))
        guard triggerDate > Date() else { return }

        let content = UNMutableNotificationContent()
        content.title = event.title
        content.body = "即将开始：\(event.timeRangeLabel)"
        content.sound = .default

        let trigger = UNCalendarNotificationTrigger(dateMatching: Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: triggerDate), repeats: false)
        let request = UNNotificationRequest(identifier: event.id.uuidString, content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Failed to schedule reminder: \(error)")
            }
        }
    }

    func cancelReminder(for event: CalendarEvent) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [event.id.uuidString])
    }
}

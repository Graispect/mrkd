//  NotificationManager.swift
//  mrkd

import Foundation
import UserNotifications
import SwiftData

struct NotificationManager {

    static func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    static func scheduleResurfaceNotifications(from context: ModelContext) {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()

        let descriptor = FetchDescriptor<Mark>()
        guard let all = try? context.fetch(descriptor) else { return }

        // schedule resurface notifications
        for mark in all where mark.resurfacedAt == nil {
            guard let date = mark.resurfaceDate, date > Date() else { continue }

            let content = UNMutableNotificationContent()
            content.title = "mrkd"
            content.body = "something resurfaced: \(mark.note)"
            content.sound = .default

            let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date)
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

            let request = UNNotificationRequest(
                identifier: "resurface-\(mark.id.uuidString)",
                content: content,
                trigger: trigger
            )
            center.add(request)
        }

        // schedule nudge notifications for wants
        for mark in all where mark.type == .want {
            let nudgeDate = mark.lastNudgedAt ?? mark.createdAt
            guard let nextNudge = Calendar.current.date(byAdding: .month, value: 1, to: nudgeDate),
                  nextNudge > Date() else { continue }

            let content = UNMutableNotificationContent()
            content.title = "mrkd"
            content.body = "still want this? \(mark.note)"
            content.sound = .default

            let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: nextNudge)
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

            let request = UNNotificationRequest(
                identifier: "nudge-\(mark.id.uuidString)",
                content: content,
                trigger: trigger
            )
            center.add(request)
        }
    }
}

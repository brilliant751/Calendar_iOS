//
//  Models.swift
//  Calendar
//
//  Created by brilliant751 on 2025/12/22.
//

import Foundation

/// Supported calendar display modes.
enum CalendarDisplayMode: String, CaseIterable, Identifiable {
    case year = "年"
    case month = "月"
    case week = "周"
    case day = "日"

    var id: String { rawValue }
}

/// Basic event model used across the app.
struct CalendarEvent: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var notes: String
    var startDate: Date
    var endDate: Date
    /// Reminder lead time in minutes before startDate.
    var remindMinutesBefore: Int?

    init(
        id: UUID = UUID(),
        title: String,
        notes: String = "",
        startDate: Date,
        endDate: Date,
        remindMinutesBefore: Int? = nil
    ) {
        self.id = id
        self.title = title
        self.notes = notes
        self.startDate = startDate
        self.endDate = endDate
        self.remindMinutesBefore = remindMinutesBefore
    }

    /// String used in lists to show start/end time.
    var timeRangeLabel: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return "\(formatter.string(from: startDate)) - \(formatter.string(from: endDate))"
    }

    /// Samples used for previews and initial data.
    static var samples: [CalendarEvent] {
        let now = Date()
        let calendar = Calendar.current
        let morningStart = calendar.date(bySettingHour: 9, minute: 0, second: 0, of: now) ?? now
        let morningEnd = calendar.date(byAdding: .hour, value: 1, to: morningStart) ?? now
        let eveningStart = calendar.date(bySettingHour: 18, minute: 30, second: 0, of: now) ?? now
        let eveningEnd = calendar.date(byAdding: .minute, value: 45, to: eveningStart) ?? now

        return [
            CalendarEvent(title: "晨会", notes: "梳理需求与风险", startDate: morningStart, endDate: morningEnd, remindMinutesBefore: 15),
            CalendarEvent(title: "健身", notes: "力量训练+拉伸", startDate: eveningStart, endDate: eveningEnd, remindMinutesBefore: 10)
        ]
    }
}

//
//  CalendarViewModel.swift
//  Calendar
//
//  Created by brilliant751 on 2025/12/22.
//

import Foundation
import Combine

/// Handles date navigation and view-mode specific derived data.
final class CalendarViewModel: ObservableObject {
    @Published var displayDate: Date = Date()
    @Published var selectedDate: Date = Date()
    @Published var mode: CalendarDisplayMode = .month

    private let calendar: Calendar
    let store: EventStore

    init(store: EventStore, calendar: Calendar = .current) {
        self.store = store
        self.calendar = calendar
    }

    var monthTitle: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年MM月"
        return formatter.string(from: displayDate)
    }

    var yearTitle: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年"
        return formatter.string(from: displayDate)
    }

    var weekRangeTitle: String {
        let days = daysInCurrentWeek()
        guard let first = days.first, let last = days.last else { return "" }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "MM.dd"
        return "\(formatter.string(from: first)) - \(formatter.string(from: last))"
    }

    func goToPrevious() {
        switch mode {
        case .year:
            displayDate = calendar.date(byAdding: .year, value: -1, to: displayDate) ?? displayDate
        case .month:
            displayDate = calendar.date(byAdding: .month, value: -1, to: displayDate) ?? displayDate
        case .week:
            displayDate = calendar.date(byAdding: .day, value: -7, to: displayDate) ?? displayDate
        case .day:
            displayDate = calendar.date(byAdding: .day, value: -1, to: displayDate) ?? displayDate
            selectedDate = displayDate
        }
    }

    func goToNext() {
        switch mode {
        case .year:
            displayDate = calendar.date(byAdding: .year, value: 1, to: displayDate) ?? displayDate
        case .month:
            displayDate = calendar.date(byAdding: .month, value: 1, to: displayDate) ?? displayDate
        case .week:
            displayDate = calendar.date(byAdding: .day, value: 7, to: displayDate) ?? displayDate
        case .day:
            displayDate = calendar.date(byAdding: .day, value: 1, to: displayDate) ?? displayDate
            selectedDate = displayDate
        }
    }

    func monthsInYear() -> [Date] {
        guard let start = calendar.date(from: calendar.dateComponents([.year], from: displayDate)) else { return [] }
        return (0..<12).compactMap { calendar.date(byAdding: .month, value: $0, to: start) }
    }

    /// Dates to render inside the current month grid, including leading/trailing days to fill weeks.
    func daysInCurrentMonth() -> [Date] {
        guard let firstDay = calendar.date(from: calendar.dateComponents([.year, .month], from: displayDate)),
              let range = calendar.range(of: .day, in: .month, for: firstDay)
        else { return [] }

        let firstWeekday = calendar.component(.weekday, from: firstDay)
        let offset = (firstWeekday - calendar.firstWeekday + 7) % 7
        let totalDays = range.count + offset
        let trailing = (7 - totalDays % 7) % 7
        let total = totalDays + trailing

        return (0..<total).compactMap { index in
            calendar.date(byAdding: .day, value: index - offset, to: firstDay)
        }
    }

    func daysInCurrentWeek() -> [Date] {
        guard let weekInterval = calendar.dateInterval(of: .weekOfYear, for: displayDate) else { return [] }
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: weekInterval.start) }
    }

    func select(_ date: Date) {
        selectedDate = date
        displayDate = date
    }
}

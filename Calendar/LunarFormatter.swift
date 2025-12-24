//
//  LunarFormatter.swift
//  Calendar
//
//  Created by brilliant751 on 2025/12/22.
//

import Foundation

/// Formats lunar (Chinese) date strings for display.
enum LunarFormatter {
    private static let lunarCalendar = Calendar(identifier: .chinese)
    private static let monthSymbols = [
        "正月", "二月", "三月", "四月", "五月", "六月",
        "七月", "八月", "九月", "十月", "冬月", "腊月"
    ]

    private static let daySymbols = [
        "初一", "初二", "初三", "初四", "初五",
        "初六", "初七", "初八", "初九", "初十",
        "十一", "十二", "十三", "十四", "十五",
        "十六", "十七", "十八", "十九", "二十",
        "廿一", "廿二", "廿三", "廿四", "廿五",
        "廿六", "廿七", "廿八", "廿九", "三十"
    ]

    /// Maps (month, day) to common lunar festivals.
    private static let festivalMapping: [LunarDay: String] = [
        LunarDay(month: 1, day: 1): "春节",
        LunarDay(month: 1, day: 15): "元宵节",
        LunarDay(month: 5, day: 5): "端午节",
        LunarDay(month: 7, day: 7): "七夕",
        LunarDay(month: 8, day: 15): "中秋节",
        LunarDay(month: 9, day: 9): "重阳节",
        LunarDay(month: 12, day: 8): "腊八节",
        LunarDay(month: 12, day: 23): "小年",
        LunarDay(month: 12, day: 29): "除夕"
    ]

    static func lunarText(for date: Date) -> String {
        let components = lunarCalendar.dateComponents([.month, .day, .isLeapMonth], from: date)
        guard let month = components.month, let day = components.day else {
            return ""
        }

        if day == 1 {
            var label = monthSymbols[safe: month - 1] ?? ""
            if components.isLeapMonth == true {
                label = "闰" + label
            }
            return label
        }

        return daySymbols[safe: day - 1] ?? ""
    }

    static func lunarHoliday(for date: Date) -> String? {
        let components = lunarCalendar.dateComponents([.month, .day], from: date)
        guard let month = components.month, let day = components.day else { return nil }
        return festivalMapping[LunarDay(month: month, day: day)]
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}

private struct LunarDay: Hashable {
    let month: Int
    let day: Int
}

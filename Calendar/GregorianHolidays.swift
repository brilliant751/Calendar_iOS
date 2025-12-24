//
//  GregorianHolidays.swift
//  Calendar
//
//  Created by brilliant751 on 2025/12/22.
//

import Foundation

/// Provides common fixed-date Gregorian holidays for display.
enum GregorianHolidays {
    /// Maps month*100 + day to holiday name.
    private static let mapping: [Int: String] = [
        101: "元旦",
        214: "情人节",
        308: "妇女节",
        312: "植树节",
        401: "愚人节",
        501: "劳动节",
        601: "儿童节",
        910: "教师节",
        1001: "国庆节",
        1224: "平安夜",
        1225: "圣诞节"
    ]

    static func holiday(for date: Date) -> String? {
        let comps = Calendar(identifier: .gregorian).dateComponents([.month, .day], from: date)
        guard let month = comps.month, let day = comps.day else { return nil }
        let key = month * 100 + day
        return mapping[key]
    }
}

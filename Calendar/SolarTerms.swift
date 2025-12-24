//
//  SolarTerms.swift
//  Calendar
//
//  Created by brilliant751 on 2025/12/22.
//

import Foundation

/// Provides common Gregorian dates for the 24 solar terms (approximate, annual fixed dates).
enum SolarTerms {
    /// Uses month*100 + day as key. Dates are approximate and may有1天偏差，适合展示用途。
    private static let mapping: [Int: String] = [
        105: "小寒",
        120: "大寒",
        204: "立春",
        219: "雨水",
        306: "惊蛰",
        321: "春分",
        405: "清明",
        420: "谷雨",
        506: "立夏",
        521: "小满",
        606: "芒种",
        621: "夏至",
        707: "小暑",
        723: "大暑",
        808: "立秋",
        823: "处暑",
        907: "白露",
        923: "秋分",
        1008: "寒露",
        1023: "霜降",
        1107: "立冬",
        1122: "小雪",
        1207: "大雪",
        1222: "冬至"
    ]

    static func term(for date: Date) -> String? {
        let comps = Calendar(identifier: .gregorian).dateComponents([.month, .day], from: date)
        guard let month = comps.month, let day = comps.day else { return nil }
        return mapping[month * 100 + day]
    }
}

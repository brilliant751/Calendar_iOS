//
//  CalendarViews.swift
//  Calendar
//
//  Created by brilliant751 on 2025/12/22.
//

import SwiftUI

struct MonthGridView: View {
    let dates: [Date]
    let selectedDate: Date
    let displayMonth: Date
    let hasEvents: (Date) -> Bool
    let onSelect: (Date) -> Void

    private let calendar = Calendar.current
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 7)

    var body: some View {
        VStack(spacing: 12) {
            weekdayHeader
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(dates, id: \.self) { date in
                    let inMonth = calendar.isDate(date, equalTo: displayMonth, toGranularity: .month)
                    let isToday = calendar.isDateInToday(date)
                    let isSelected = calendar.isDate(date, inSameDayAs: selectedDate)
                        let holidayText = GregorianHolidays.holiday(for: date)
                        let solarTerm = SolarTerms.term(for: date)
                        let lunarFestival = LunarFormatter.lunarHoliday(for: date)
                        let lunarText = LunarFormatter.lunarText(for: date)
                        let secondaryText = holidayText ?? solarTerm ?? lunarFestival ?? lunarText

                    VStack(spacing: 4) {
                        Text("\(calendar.component(.day, from: date))")
                            .font(.headline)
                            .foregroundStyle(inMonth ? .primary : Color.secondary.opacity(0.4))
                            .frame(maxWidth: .infinity)
                        Text(secondaryText)
                            .font(.caption2)
                            .foregroundStyle(inMonth ? .secondary : Color.secondary.opacity(0.4))
                            .lineLimit(1)

                        if hasEvents(date) {
                            Circle()
                                .fill(isSelected ? Color.white : Color.accentColor)
                                .frame(width: 6, height: 6)
                        } else {
                            Circle()
                                .fill(Color.clear)
                                .frame(width: 6, height: 6)
                        }
                    }
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity)
                    .background {
                        if isSelected {
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color.accentColor)
                                .shadow(radius: 3)
                        } else if isToday {
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.accentColor, lineWidth: 1.2)
                        }
                    }
                    .foregroundStyle(isSelected ? Color.white : Color.primary)
                    .contentShape(Rectangle())
                    .onTapGesture { onSelect(date) }
                }
            }
        }
    }

    private var weekdayHeader: some View {
        let symbols = calendar.shortWeekdaySymbols
        return HStack {
            ForEach(symbols.indices, id: \.self) { index in
                Text(symbols[index])
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
            }
        }
    }
}

struct YearGridView: View {
    let months: [Date]
    let selectedDate: Date
    let onSelect: (Date) -> Void

    private let calendar = Calendar.current
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 3)

    var body: some View {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "MMM"

        return LazyVGrid(columns: columns, spacing: 12) {
            ForEach(months, id: \.self) { month in
                let isCurrentMonth = calendar.isDate(month, equalTo: Date(), toGranularity: .month)
                let isSelected = calendar.isDate(month, equalTo: selectedDate, toGranularity: .month)

                VStack {
                    Text(formatter.string(from: month))
                        .font(.headline)
                    Text("\(calendar.component(.month, from: month))月")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, minHeight: 50)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(isSelected ? Color.accentColor : Color(.secondarySystemBackground))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(isCurrentMonth ? Color.accentColor : Color.clear, lineWidth: 1.2)
                )
                .foregroundStyle(isSelected ? Color.white : Color.primary)
                .onTapGesture { onSelect(month) }
            }
        }
    }
}

struct WeekStripView: View {
    let dates: [Date]
    let selectedDate: Date
    let hasEvents: (Date) -> Bool
    let onSelect: (Date) -> Void

    private let calendar = Calendar.current

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(dates, id: \.self) { date in
                        let isSelected = calendar.isDate(date, inSameDayAs: selectedDate)
                        let isToday = calendar.isDateInToday(date)
                        let holidayText = GregorianHolidays.holiday(for: date)
                        let solarTerm = SolarTerms.term(for: date)
                        let lunarFestival = LunarFormatter.lunarHoliday(for: date)
                        let lunarText = LunarFormatter.lunarText(for: date)
                        let secondaryText = holidayText ?? solarTerm ?? lunarFestival ?? lunarText

                        VStack(spacing: 6) {
                            Text(weekdaySymbol(for: date))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text("\(calendar.component(.day, from: date))")
                                .font(.title3.weight(.medium))
                            Text(secondaryText)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                            Circle()
                                .fill(hasEvents(date) ? (isSelected ? Color.white : Color.accentColor) : Color.clear)
                                .frame(width: 6, height: 6)
                        }
                        .frame(width: 70, height: 90)
                        .background {
                            if isSelected {
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(Color.accentColor)
                                    .shadow(radius: 3)
                            } else if isToday {
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(Color.accentColor, lineWidth: 1.2)
                            }
                        }
                        .foregroundStyle(isSelected ? Color.white : Color.primary)
                        .contentShape(Rectangle())
                        .onTapGesture { onSelect(date) }
                    }
                }
                .padding(.horizontal, 2)
            }
        }
    }

    private func weekdaySymbol(for date: Date) -> String {
        let index = calendar.component(.weekday, from: date) - 1
        return calendar.shortWeekdaySymbols[index]
    }
}

struct DayHeaderView: View {
    let date: Date

    var body: some View {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "EEEE, MMM d"
        let dayNumberFormatter = DateFormatter()
        dayNumberFormatter.dateFormat = "d"
        let holidayText = GregorianHolidays.holiday(for: date)
        let solarTerm = SolarTerms.term(for: date)
        let lunarFestival = LunarFormatter.lunarHoliday(for: date)
        let lunarText = LunarFormatter.lunarText(for: date)

        return HStack(alignment: .lastTextBaseline, spacing: 12) {
            Text(dayNumberFormatter.string(from: date))
                .font(.system(size: 52, weight: .bold))
            VStack(alignment: .leading, spacing: 4) {
                Text(formatter.string(from: date))
                    .font(.headline)
                if let holidayText {
                    Text(holidayText)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                } else if let solarTerm {
                    Text(solarTerm)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                } else if let lunarFestival {
                    Text(lunarFestival)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                } else if lunarText.isEmpty == false {
                    Text("农历 \(lunarText)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Text(Calendar.current.isDateInToday(date) ? "今天" : "")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct EventCard: View {
    let event: CalendarEvent

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(event.title.isEmpty ? "未命名日程" : event.title)
                    .font(.headline)
                Spacer()
                Text(event.timeRangeLabel)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            if event.notes.isEmpty == false {
                Text(event.notes)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            if let remind = event.remindMinutesBefore {
                Label("提前 \(remind) 分钟提醒", systemImage: "bell.fill")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 14).fill(Color(.secondarySystemBackground)))
    }
}

struct EventFormView: View {
    @Environment(\.dismiss) private var dismiss

    let event: CalendarEvent?
    let defaultDate: Date
    let onSave: (CalendarEvent) -> Void
    let onDelete: ((CalendarEvent) -> Void)?

    @State private var title: String
    @State private var notes: String
    @State private var startDate: Date
    @State private var endDate: Date
    @State private var remindSelection: Int
    @State private var showValidation = false

    private let remindOptions: [Int] = [-1, 5, 10, 30, 60, 120]

    init(
        event: CalendarEvent?,
        defaultDate: Date,
        onSave: @escaping (CalendarEvent) -> Void,
        onDelete: ((CalendarEvent) -> Void)? = nil
    ) {
        self.event = event
        self.defaultDate = defaultDate
        self.onSave = onSave
        self.onDelete = onDelete

        _title = State(initialValue: event?.title ?? "")
        _notes = State(initialValue: event?.notes ?? "")
        _startDate = State(initialValue: event?.startDate ?? defaultDate)
        _endDate = State(initialValue: event?.endDate ?? defaultDate.addingTimeInterval(3600))
        _remindSelection = State(initialValue: event?.remindMinutesBefore ?? -1)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("日程信息")) {
                    TextField("标题", text: $title)
                    TextField("备注", text: $notes, axis: .vertical)
                        .lineLimit(1...3)
                }

                Section(header: Text("时间")) {
                    DatePicker("开始", selection: $startDate)
                        .onChange(of: startDate) { _, newValue in
                            if endDate < newValue {
                                endDate = newValue.addingTimeInterval(1800)
                            }
                        }
                    DatePicker("结束", selection: $endDate)
                }

                Section(header: Text("提醒")) {
                    Picker("提醒", selection: $remindSelection) {
                        Text("不提醒").tag(-1)
                        ForEach(remindOptions.filter { $0 != -1 }, id: \.self) { value in
                            Text("提前 \(value) 分钟").tag(value)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                if let event, let onDelete {
                    Section {
                        Button(role: .destructive) {
                            onDelete(event)
                            dismiss()
                        } label: {
                            Label("删除日程", systemImage: "trash")
                        }
                    }
                }
            }
            .navigationTitle(event == nil ? "新建日程" : "编辑日程")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { save() }
                }
            }
            .alert("结束时间需晚于开始时间", isPresented: $showValidation) {
                Button("好的", role: .cancel) { }
            }
        }
    }

    private func save() {
        guard endDate >= startDate else {
            showValidation = true
            return
        }

        let reminder = remindSelection == -1 ? nil : remindSelection
        let newEvent = CalendarEvent(
            id: event?.id ?? UUID(),
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines),
            startDate: startDate,
            endDate: endDate,
            remindMinutesBefore: reminder
        )

        onSave(newEvent)
        dismiss()
    }
}

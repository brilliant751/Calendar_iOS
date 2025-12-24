//
//  ContentView.swift
//  Calendar
//
//  Created by brilliant751 on 2025/12/22.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var store: EventStore
    @StateObject private var viewModel: CalendarViewModel
    @State private var editingEvent: CalendarEvent?
    @State private var showYearPicker = false
    @State private var yearPickerBaseYear = Calendar.current.component(.year, from: Date())
    @State private var yearPickerSelectedYear = Calendar.current.component(.year, from: Date())

    init() {
        let store = EventStore()
        _store = StateObject(wrappedValue: store)
        _viewModel = StateObject(wrappedValue: CalendarViewModel(store: store))
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                modePicker
                header
                calendarSwitcher
                eventsSection
            }
            .padding()
            .navigationTitle("日历")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        editingEvent = CalendarEvent(title: "", startDate: viewModel.selectedDate, endDate: viewModel.selectedDate.addingTimeInterval(3600))
                    } label: {
                        Label("添加日程", systemImage: "plus.circle.fill")
                    }
                }
            }
            .sheet(item: $editingEvent, onDismiss: { editingEvent = nil }) { event in
                EventFormView(
                    event: event,
                    defaultDate: viewModel.selectedDate,
                    onSave: { event in
                        store.addOrUpdate(event)
                        viewModel.select(event.startDate)
                        editingEvent = nil
                    },
                    onDelete: { event in
                        store.delete(event)
                        editingEvent = nil
                    }
                )
            }
            .sheet(isPresented: $showYearPicker) {
                YearPickerSheet(
                    baseYear: yearPickerBaseYear,
                    selectedYear: yearPickerSelectedYear
                ) { year in
                    if let targetDate = Calendar.current.date(from: DateComponents(year: year, month: 1, day: 1)) {
                        viewModel.select(targetDate)
                    }
                    yearPickerSelectedYear = year
                    yearPickerBaseYear = year
                    showYearPicker = false
                }
            }
            .task {
                await NotificationManager.shared.requestAuthorization()
            }
        }
    }

    private var modePicker: some View {
        Picker("显示模式", selection: $viewModel.mode) {
            ForEach(CalendarDisplayMode.allCases) { mode in
                Text(mode.rawValue).tag(mode)
            }
        }
        .pickerStyle(.segmented)
    }

    private var header: some View {
        HStack {
            titleSection
            Spacer()
            HStack(spacing: 12) {
                Button(action: viewModel.goToPrevious) {
                    Image(systemName: "chevron.left")
                }
                Button(action: viewModel.goToNext) {
                    Image(systemName: "chevron.right")
                }
            }
            .buttonStyle(.bordered)
        }
    }

    private var titleSection: some View {
        Button {
            guard viewModel.mode == .year else { return }
            let currentYear = Calendar.current.component(.year, from: viewModel.displayDate)
            yearPickerBaseYear = currentYear
            yearPickerSelectedYear = currentYear
            showYearPicker = true
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(titleForMode())
                    .font(.title2.weight(.semibold))
                Text(formattedDate(viewModel.selectedDate))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(.plain)
        .disabled(viewModel.mode != .year)
    }

    @ViewBuilder
    private var calendarSwitcher: some View {
        switch viewModel.mode {
        case .year:
            YearGridView(
                months: viewModel.monthsInYear(),
                selectedDate: viewModel.selectedDate,
                onSelect: { date in
                    viewModel.select(date)
                    viewModel.mode = .month
                }
            )
        case .month:
            MonthGridView(
                dates: viewModel.daysInCurrentMonth(),
                selectedDate: viewModel.selectedDate,
                displayMonth: viewModel.displayDate,
                hasEvents: { store.events(for: $0).isEmpty == false },
                onSelect: { viewModel.select($0) }
            )
        case .week:
            WeekStripView(
                dates: viewModel.daysInCurrentWeek(),
                selectedDate: viewModel.selectedDate,
                hasEvents: { store.events(for: $0).isEmpty == false },
                onSelect: { viewModel.select($0) }
            )
        case .day:
            DayHeaderView(date: viewModel.selectedDate)
        }
    }

    private var eventsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("日程")
                    .font(.headline)
                Spacer()
                Button {
                    editingEvent = CalendarEvent(title: "", startDate: viewModel.selectedDate, endDate: viewModel.selectedDate.addingTimeInterval(3600))
                } label: {
                    Label("新增", systemImage: "plus")
                }
                .buttonStyle(.borderless)
            }

            if store.events(for: viewModel.selectedDate).isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "calendar.badge.plus")
                        .font(.largeTitle)
                        .foregroundStyle(.secondary)
                    Text("暂无日程")
                        .font(.headline)
                    Text("点击右上角添加新日程")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
            } else {
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(store.events(for: viewModel.selectedDate)) { event in
                            EventCard(event: event)
                                .onTapGesture {
                                    editingEvent = event
                                }
                                .contextMenu {
                                    Button(role: .destructive) {
                                        store.delete(event)
                                    } label: {
                                        Label("删除", systemImage: "trash")
                                    }
                                }
                        }
                    }
                }
            }
        }
    }

    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年MM月dd日 EEEE"
        return formatter.string(from: date)
    }

private func titleForMode() -> String {
    switch viewModel.mode {
    case .year:
        return viewModel.yearTitle
    case .week:
            return viewModel.weekRangeTitle
        default:
            return viewModel.monthTitle
        }
    }
}

struct YearPickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var decadeStart: Int

    let selectedYear: Int
    let onSelect: (Int) -> Void

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 4)

    init(baseYear: Int, selectedYear: Int, onSelect: @escaping (Int) -> Void) {
        _decadeStart = State(initialValue: (baseYear / 10) * 10)
        self.selectedYear = selectedYear
        self.onSelect = onSelect
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                HStack {
                    Button {
                        decadeStart -= 10
                    } label: {
                        Image(systemName: "chevron.left")
                    }
                    .buttonStyle(.bordered)

                    Spacer()

                    Text("\(String(decadeStart)) - \(String(decadeStart + 9))")
                        .font(.headline)

                    Spacer()

                    Button {
                        decadeStart += 10
                    } label: {
                        Image(systemName: "chevron.right")
                    }
                    .buttonStyle(.bordered)
                }

                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(decadeStart..<(decadeStart + 10), id: \.self) { year in
                        let isSelected = year == selectedYear
                        let isCurrent = year == Calendar.current.component(.year, from: Date())

                        Button {
                            onSelect(year)
                            dismiss()
                        } label: {
                            VStack(spacing: 6) {
                                Text(String(year))
                                    .font(.headline)
                                if isCurrent {
                                    Text("今年")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .frame(maxWidth: .infinity, minHeight: 60)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(isSelected ? Color.accentColor : Color(.secondarySystemBackground))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(isCurrent ? Color.accentColor : Color.clear, lineWidth: 1)
                            )
                            .foregroundStyle(isSelected ? Color.white : Color.primary)
                        }
                        .buttonStyle(.plain)
                    }
                }

                Spacer()
            }
            .padding()
            .navigationTitle("选择年份")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    ContentView()
}

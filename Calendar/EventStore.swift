//
//  EventStore.swift
//  Calendar
//
//  Created by brilliant751 on 2025/12/22.
//

import Foundation
import Combine

/// Persists events locally and keeps the in-memory list in sync.
final class EventStore: ObservableObject {
    @Published private(set) var events: [CalendarEvent] = []

    private let storageURL: URL = {
        let directory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first ?? FileManager.default.temporaryDirectory
        return directory.appendingPathComponent("calendar_events.json")
    }()

    private let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }()

    private let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()

    init() {
        load()
    }

    func events(for date: Date) -> [CalendarEvent] {
        events
            .filter { Calendar.current.isDate($0.startDate, inSameDayAs: date) }
            .sorted { $0.startDate < $1.startDate }
    }

    func addOrUpdate(_ event: CalendarEvent) {
        if let index = events.firstIndex(where: { $0.id == event.id }) {
            events[index] = event
        } else {
            events.append(event)
        }
        persist()
        NotificationManager.shared.cancelReminder(for: event)
        NotificationManager.shared.scheduleReminder(for: event)
    }

    func delete(_ event: CalendarEvent) {
        events.removeAll { $0.id == event.id }
        persist()
        NotificationManager.shared.cancelReminder(for: event)
    }

    private func load() {
        guard FileManager.default.fileExists(atPath: storageURL.path) else {
            events = []
            return
        }

        do {
            let data = try Data(contentsOf: storageURL)
            events = try decoder.decode([CalendarEvent].self, from: data)
        } catch {
            print("Failed to load events: \(error)")
            events = []
        }
    }

    private func persist() {
        do {
            let data = try encoder.encode(events)
            try data.write(to: storageURL, options: .atomic)
        } catch {
            print("Failed to persist events: \(error)")
        }
    }
}

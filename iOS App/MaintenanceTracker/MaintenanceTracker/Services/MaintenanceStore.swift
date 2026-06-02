import Foundation

@MainActor
final class MaintenanceStore: ObservableObject {
    @Published private(set) var records: [String: MaintenanceRecord] = [:]

    private let storageKey = "maintenance.records"

    init() {
        load()
    }

    func record(for item: MaintenanceItem) -> MaintenanceRecord? {
        records[item.id]
    }

    func markCompleted(item: MaintenanceItem, on date: Date = .now, intervalDays: Int? = nil) {
        let days = intervalDays ?? item.defaultIntervalDays
        let next = Calendar.current.date(byAdding: .day, value: days, to: date) ?? date
        records[item.id] = MaintenanceRecord(
            lastCompleted: date,
            nextDue: next,
            intervalDays: days
        )
        save()
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode([String: MaintenanceRecord].self, from: data) else {
            return
        }
        records = decoded
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(records) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }
}

import Foundation

struct MaintenanceItem: Identifiable, Hashable, Codable {
    let id: String
    let name: String
    let systemImage: String
    let defaultIntervalDays: Int
    let category: MaintenanceCategory

    static let houseItems: [MaintenanceItem] = [
        MaintenanceItem(id: "house.ac", name: "A/C", systemImage: "air.conditioner.horizontal.fill", defaultIntervalDays: 90, category: .house),
        MaintenanceItem(id: "house.dishwasher", name: "Dishwasher", systemImage: "dishwasher.fill", defaultIntervalDays: 180, category: .house),
        MaintenanceItem(id: "house.fridge", name: "Fridge", systemImage: "refrigerator.fill", defaultIntervalDays: 180, category: .house),
        MaintenanceItem(id: "house.waterHeater", name: "Water Heater", systemImage: "drop.fill", defaultIntervalDays: 365, category: .house),
        MaintenanceItem(id: "house.furnace", name: "Furnace", systemImage: "flame.fill", defaultIntervalDays: 365, category: .house),
        MaintenanceItem(id: "house.smokeDetector", name: "Smoke Detectors", systemImage: "sensor.fill", defaultIntervalDays: 180, category: .house),
        MaintenanceItem(id: "house.gutters", name: "Gutters", systemImage: "cloud.rain.fill", defaultIntervalDays: 180, category: .house),
        MaintenanceItem(id: "house.hvacFilter", name: "HVAC Filter", systemImage: "wind", defaultIntervalDays: 90, category: .house),
    ]

    static let carItems: [MaintenanceItem] = [
        MaintenanceItem(id: "car.tires", name: "Tires / Wheels", systemImage: "circle.circle.fill", defaultIntervalDays: 180, category: .car),
        MaintenanceItem(id: "car.oil", name: "Oil Change", systemImage: "drop.circle.fill", defaultIntervalDays: 90, category: .car),
        MaintenanceItem(id: "car.transmission", name: "Transmission", systemImage: "gearshape.2.fill", defaultIntervalDays: 365, category: .car),
        MaintenanceItem(id: "car.wash", name: "Car Wash", systemImage: "sparkles", defaultIntervalDays: 14, category: .car),
        MaintenanceItem(id: "car.brakes", name: "Brakes", systemImage: "exclamationmark.circle.fill", defaultIntervalDays: 365, category: .car),
        MaintenanceItem(id: "car.battery", name: "Battery", systemImage: "battery.100.bolt", defaultIntervalDays: 365, category: .car),
        MaintenanceItem(id: "car.coolant", name: "Coolant", systemImage: "thermometer.medium", defaultIntervalDays: 365, category: .car),
        MaintenanceItem(id: "car.inspection", name: "Inspection", systemImage: "checkmark.seal.fill", defaultIntervalDays: 365, category: .car),
    ]

    static let officeItems: [MaintenanceItem] = [
        MaintenanceItem(id: "office.printer", name: "Printer", systemImage: "printer.fill", defaultIntervalDays: 90, category: .office),
        MaintenanceItem(id: "office.computer", name: "Computers", systemImage: "desktopcomputer", defaultIntervalDays: 180, category: .office),
        MaintenanceItem(id: "office.network", name: "Network / Wi‑Fi", systemImage: "wifi", defaultIntervalDays: 180, category: .office),
        MaintenanceItem(id: "office.lights", name: "Lighting", systemImage: "lightbulb.fill", defaultIntervalDays: 365, category: .office),
        MaintenanceItem(id: "office.hvac", name: "Office HVAC", systemImage: "fan.fill", defaultIntervalDays: 90, category: .office),
        MaintenanceItem(id: "office.fireExtinguisher", name: "Fire Extinguisher", systemImage: "flame.circle.fill", defaultIntervalDays: 365, category: .office),
        MaintenanceItem(id: "office.coffee", name: "Coffee Machine", systemImage: "cup.and.saucer.fill", defaultIntervalDays: 30, category: .office),
        MaintenanceItem(id: "office.cleaning", name: "Deep Clean", systemImage: "bubbles.and.sparkles.fill", defaultIntervalDays: 30, category: .office),
    ]
}

struct MaintenanceRecord: Codable, Equatable {
    var lastCompleted: Date
    var nextDue: Date
    var intervalDays: Int
}

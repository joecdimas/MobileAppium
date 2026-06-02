import Foundation

enum MaintenanceCategory: String, CaseIterable, Identifiable, Codable {
    case house
    case car
    case office

    var id: String { rawValue }

    var title: String {
        switch self {
        case .house: return "House"
        case .car: return "Car"
        case .office: return "Office"
        }
    }

    var systemImage: String {
        switch self {
        case .house: return "house.fill"
        case .car: return "car.fill"
        case .office: return "building.2.fill"
        }
    }

    var items: [MaintenanceItem] {
        switch self {
        case .house: return MaintenanceItem.houseItems
        case .car: return MaintenanceItem.carItems
        case .office: return MaintenanceItem.officeItems
        }
    }
}

import SwiftUI

struct ContentView: View {
    private let columns = [
        GridItem(.flexible(), spacing: 20),
        GridItem(.flexible(), spacing: 20),
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Maintenance Tracker")
                        .font(.largeTitle.bold())
                    Text("Choose a location to manage upkeep tasks.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal)
                .padding(.top, 8)

                LazyVGrid(columns: columns, spacing: 20) {
                    ForEach(MaintenanceCategory.allCases) { category in
                        NavigationLink(value: category) {
                            CategoryTile(category: category)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationDestination(for: MaintenanceCategory.self) { category in
                CategoryDetailView(category: category)
            }
        }
    }
}

struct CategoryTile: View {
    let category: MaintenanceCategory

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: category.systemImage)
                .font(.system(size: 44))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(tileColor)

            Text(category.title)
                .font(.headline)
        }
        .frame(maxWidth: .infinity)
        .frame(minHeight: 140)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(tileColor.opacity(0.25), lineWidth: 1)
        )
        .accessibilityIdentifier("category_\(category.rawValue)")
        .accessibilityLabel(category.title)
    }

    private var tileColor: Color {
        switch category {
        case .house: return .orange
        case .car: return .blue
        case .office: return .purple
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(MaintenanceStore())
        .environmentObject(NotificationManager())
}

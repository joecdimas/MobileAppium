import SwiftUI

struct CategoryDetailView: View {
    let category: MaintenanceCategory

    private let columns = [
        GridItem(.adaptive(minimum: 100), spacing: 16),
    ]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(category.items) { item in
                    NavigationLink(value: item) {
                        ItemIconCell(item: item)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(category.title)
        .navigationBarTitleDisplayMode(.large)
        .navigationDestination(for: MaintenanceItem.self) { item in
            MaintenanceItemDetailView(item: item)
        }
    }
}

struct ItemIconCell: View {
    let item: MaintenanceItem
    @EnvironmentObject private var store: MaintenanceStore

    var body: some View {
        VStack(spacing: 10) {
            ZStack(alignment: .topTrailing) {
                Image(systemName: item.systemImage)
                    .font(.system(size: 32))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(accent)
                    .frame(width: 64, height: 64)
                    .background(
                        Circle()
                            .fill(Color(.tertiarySystemGroupedBackground))
                    )

                if let record = store.record(for: item), record.nextDue > .now {
                    Image(systemName: "bell.fill")
                        .font(.caption2)
                        .foregroundStyle(.green)
                        .padding(4)
                }
            }

            Text(item.name)
                .font(.caption)
                .multilineTextAlignment(.center)
                .foregroundStyle(.primary)
                .lineLimit(2)
                .minimumScaleFactor(0.8)

            if let record = store.record(for: item) {
                Text(record.nextDue, style: .date)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .padding(.horizontal, 8)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
        )
        .accessibilityIdentifier("maintenance_\(item.id.replacingOccurrences(of: ".", with: "_"))")
        .accessibilityLabel(item.name)
    }

    private var accent: Color {
        switch item.category {
        case .house: return .orange
        case .car: return .blue
        case .office: return .purple
        }
    }
}

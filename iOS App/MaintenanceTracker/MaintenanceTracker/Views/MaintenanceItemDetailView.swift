import SwiftUI

struct MaintenanceItemDetailView: View {
    let item: MaintenanceItem

    @EnvironmentObject private var store: MaintenanceStore
    @EnvironmentObject private var notifications: NotificationManager

    @State private var showCompletionAlert = false
    @State private var showScheduleSheet = false
    @State private var selectedIntervalDays: Int
    @State private var scheduledConfirmation: String?

    init(item: MaintenanceItem) {
        self.item = item
        _selectedIntervalDays = State(initialValue: item.defaultIntervalDays)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Image(systemName: item.systemImage)
                    .font(.system(size: 72))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(accent)
                    .padding(.top, 24)

                Text(item.name)
                    .font(.title.bold())

                if let record = store.record(for: item) {
                    statusCard(record: record)
                } else {
                    Text("No maintenance logged yet. Tap below when you complete a service.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }

                Button {
                    showCompletionAlert = true
                } label: {
                    Label("Log Maintenance", systemImage: "checkmark.circle.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                }
                .buttonStyle(.borderedProminent)
                .tint(accent)
                .padding(.horizontal)

                if let scheduledConfirmation {
                    Text(scheduledConfirmation)
                        .font(.footnote)
                        .foregroundStyle(.green)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                        .accessibilityIdentifier("label_reminder_confirmation")
                }
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(item.name)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            showCompletionAlert = true
        }
        .alert("Maintenance completed?", isPresented: $showCompletionAlert) {
            Button("Yes, I completed it") {
                showScheduleSheet = true
            }
            .accessibilityIdentifier("button_maintenance_completed_yes")
            Button("Not yet", role: .cancel) {}
            .accessibilityIdentifier("button_maintenance_completed_no")
        } message: {
            Text("Have you finished the maintenance task for \(item.name)?")
        }
        .sheet(isPresented: $showScheduleSheet) {
            ScheduleReminderSheet(
                item: item,
                intervalDays: $selectedIntervalDays,
                onConfirm: scheduleNextReminder
            )
        }
    }

    @ViewBuilder
    private func statusCard(record: MaintenanceRecord) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Last completed", systemImage: "calendar.badge.checkmark")
                .font(.subheadline.weight(.semibold))
            Text(record.lastCompleted, style: .date)
                .foregroundStyle(.secondary)

            Divider()

            Label("Next service due", systemImage: "bell.badge")
                .font(.subheadline.weight(.semibold))
            Text(record.nextDue, style: .date)
                .foregroundStyle(record.nextDue < .now ? .red : .secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
        )
        .padding(.horizontal)
    }

    private var accent: Color {
        switch item.category {
        case .house: return .orange
        case .car: return .blue
        case .office: return .purple
        }
    }

    private func scheduleNextReminder() {
        let completedDate = Date.now
        store.markCompleted(item: item, on: completedDate, intervalDays: selectedIntervalDays)

        guard let record = store.record(for: item) else { return }

        Task {
            await notifications.scheduleReminder(for: item, dueDate: record.nextDue)
            await notifications.refreshStatus()

            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            formatter.timeStyle = .short
            scheduledConfirmation = "Reminder set for \(formatter.string(from: record.nextDue))."
        }

        showScheduleSheet = false
    }
}

struct ScheduleReminderSheet: View {
    let item: MaintenanceItem
    @Binding var intervalDays: Int
    let onConfirm: () -> Void

    @Environment(\.dismiss) private var dismiss

    private var intervalOptions: [Int] {
        var options = [7, 14, 30, 90, 180, 365]
        if !options.contains(intervalDays) {
            options.append(intervalDays)
            options.sort()
        }
        return options
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text("We'll notify you when it's time to service \(item.name) again.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Section("Remind me again in") {
                    Picker("Interval", selection: $intervalDays) {
                        ForEach(intervalOptions, id: \.self) { days in
                            Text(intervalLabel(days)).tag(days)
                        }
                    }
                    .pickerStyle(.inline)
                }

                if let next = Calendar.current.date(byAdding: .day, value: intervalDays, to: .now) {
                    Section("Next reminder") {
                        Text(next, style: .date)
                        Text(next, style: .time)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Schedule Reminder")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Set Reminder") {
                        onConfirm()
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .accessibilityIdentifier("button_set_reminder")
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func intervalLabel(_ days: Int) -> String {
        switch days {
        case 7: return "1 week"
        case 14: return "2 weeks"
        case 30: return "1 month"
        case 90: return "3 months"
        case 180: return "6 months"
        case 365: return "1 year"
        default: return "\(days) days"
        }
    }
}

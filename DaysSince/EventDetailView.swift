import SwiftUI

struct EventDetailView: View {
    let eventID: UUID

    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss

    @State private var showingEdit = false
    @State private var confirmingReset = false
    @State private var confirmingDelete = false

    var body: some View {
        Group {
            if let event = model.event(id: eventID) {
                content(event)
            } else {
                ContentUnavailableView("Event Not Found", systemImage: "questionmark.circle")
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func content(_ event: Event) -> some View {
        let days = event.days()
        let best = event.bestDays()

        List {
            Section {
                VStack(spacing: 6) {
                    EventBadge(event: event, size: 64)
                        .padding(.bottom, 4)
                    Text("\(days)")
                        .font(.system(size: 88, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .foregroundStyle(Theme.color(event.colorName))
                        .contentTransition(.numericText())
                    Text("\(days.dayWord) since")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                    Text(event.title)
                        .font(.title2.weight(.semibold))
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .listRowBackground(Color.clear)
                .accessibilityElement(children: .combine)
            }

            Section {
                LabeledContent("Started", value: event.startDate.formatted(date: .long, time: .omitted))
                if let exact = Self.breakdown(from: event.startDate) {
                    LabeledContent("That's", value: exact)
                }
                LabeledContent("Best streak", value: "\(best) \(best.dayWord)")
            }

            if !event.history.isEmpty {
                Section("Previous Streaks") {
                    ForEach(event.history.reversed()) { streak in
                        LabeledContent(
                            Self.range(streak),
                            value: "\(streak.days) \(streak.days.dayWord)"
                        )
                    }
                }
            }

            Section {
                Button("Reset to Today", systemImage: "arrow.counterclockwise") {
                    confirmingReset = true
                }
                Button("Delete Event", systemImage: "trash", role: .destructive) {
                    confirmingDelete = true
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Edit") { showingEdit = true }
            }
        }
        .sheet(isPresented: $showingEdit) {
            EventEditorView(event: event)
        }
        .confirmationDialog(
            "Start \u{201C}\(event.title)\u{201D} over from today?",
            isPresented: $confirmingReset,
            titleVisibility: .visible
        ) {
            Button("Reset to Today", role: .destructive) {
                withAnimation { model.reset(id: event.id) }
            }
        } message: {
            Text(days > 0
                ? "Your current streak of \(days) \(days.dayWord) will be saved under Previous Streaks."
                : "The count is already at zero.")
        }
        .confirmationDialog(
            "Delete \u{201C}\(event.title)\u{201D}?",
            isPresented: $confirmingDelete,
            titleVisibility: .visible
        ) {
            Button("Delete Event", role: .destructive) {
                model.delete(id: event.id)
                dismiss()
            }
        } message: {
            Text("This removes the event and its streak history. It can't be undone.")
        }
    }

    /// "1 year, 2 months, 3 days", shown once the count is past a month.
    private static func breakdown(from start: Date, to now: Date = .now) -> String? {
        let calendar = Calendar.current
        let components = calendar.dateComponents(
            [.year, .month, .day],
            from: calendar.startOfDay(for: start),
            to: calendar.startOfDay(for: now)
        )
        guard (components.year ?? 0) > 0 || (components.month ?? 0) > 0 else { return nil }
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.year, .month, .day]
        formatter.unitsStyle = .full
        return formatter.string(from: components)
    }

    private static func range(_ streak: Streak) -> String {
        let start = streak.start.formatted(date: .abbreviated, time: .omitted)
        let end = streak.end.formatted(date: .abbreviated, time: .omitted)
        return "\(start) \u{2013} \(end)"
    }
}

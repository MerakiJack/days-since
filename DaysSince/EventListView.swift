import SwiftUI

struct EventListView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.scenePhase) private var scenePhase

    @State private var path: [UUID] = []
    @State private var showingAdd = false
    /// Re-read when the app comes forward or the date changes, so counts stay current.
    @State private var now = Date.now

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if model.events.isEmpty {
                    emptyState
                } else {
                    eventList
                }
            }
            .navigationTitle("Days Since")
            .navigationDestination(for: UUID.self) { id in
                EventDetailView(eventID: id)
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    if !model.events.isEmpty {
                        EditButton()
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAdd = true
                    } label: {
                        Label("Add Event", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAdd) {
                EventEditorView(event: nil)
            }
        }
        .onOpenURL { url in
            if let id = Event.id(fromDeepLink: url), model.event(id: id) != nil {
                path = [id]
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { now = .now }
        }
        .task {
            for await _ in NotificationCenter.default.notifications(named: .NSCalendarDayChanged) {
                now = .now
            }
        }
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label("No Events Yet", systemImage: "calendar.badge.plus")
        } description: {
            Text("Add something to count from: the day you quit, the day you started, or the last time it happened.")
        } actions: {
            Button("Add Event") { showingAdd = true }
                .buttonStyle(.borderedProminent)
        }
    }

    private var eventList: some View {
        List {
            Section {
                ForEach(model.events) { event in
                    NavigationLink(value: event.id) {
                        EventRow(event: event, now: now)
                    }
                }
                .onDelete { model.delete(at: $0) }
                .onMove { model.move(from: $0, to: $1) }
            } footer: {
                footer
            }
        }
    }

    @ViewBuilder
    private var footer: some View {
        if let error = model.lastSaveError {
            Text("Couldn't save your changes: \(error)")
                .foregroundStyle(.red)
        } else if !EventStore.isShared {
            Text("Widgets can't see these events yet because the App Group isn't set up. See the README for the signing steps.")
        }
    }
}

struct EventRow: View {
    let event: Event
    let now: Date

    var body: some View {
        let days = event.days(asOf: now)
        HStack(spacing: 14) {
            EventBadge(event: event, size: 40)
            VStack(alignment: .leading, spacing: 2) {
                Text(event.title)
                    .font(.headline)
                    .lineLimit(2)
                Text("Since \(event.startDate.formatted(date: .abbreviated, time: .omitted))")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 8)
            VStack(alignment: .trailing, spacing: 0) {
                Text("\(days)")
                    .font(.system(.title, design: .rounded, weight: .bold))
                    .monospacedDigit()
                Text(days.dayWord)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }
}

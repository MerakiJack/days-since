import Observation
import SwiftUI
import WidgetKit

/// Holds the event list for the app's screens. Every change is written to disk
/// and the widgets are told to refresh.
@Observable
final class AppModel {
    private(set) var events: [Event] = []
    private(set) var lastSaveError: String? = nil

    init() {
        events = EventStore.load()
    }

    func event(id: UUID) -> Event? {
        events.first { $0.id == id }
    }

    func add(_ event: Event) {
        events.append(event)
        persist()
    }

    func update(_ event: Event) {
        guard let index = events.firstIndex(where: { $0.id == event.id }) else { return }
        events[index] = event
        persist()
    }

    func delete(at offsets: IndexSet) {
        events.remove(atOffsets: offsets)
        persist()
    }

    func delete(id: UUID) {
        events.removeAll { $0.id == id }
        persist()
    }

    func move(from source: IndexSet, to destination: Int) {
        events.move(fromOffsets: source, toOffset: destination)
        persist()
    }

    /// Starts the count over. The run that just ended is kept in the event's
    /// history if it lasted at least a day.
    func reset(id: UUID, to date: Date = .now) {
        guard let index = events.firstIndex(where: { $0.id == id }) else { return }
        let finished = Streak(start: events[index].startDate, end: date)
        if finished.days > 0 {
            events[index].history.append(finished)
        }
        events[index].startDate = date
        persist()
    }

    private func persist() {
        do {
            try EventStore.save(events)
            lastSaveError = nil
        } catch {
            lastSaveError = error.localizedDescription
        }
        WidgetCenter.shared.reloadAllTimelines()
    }
}

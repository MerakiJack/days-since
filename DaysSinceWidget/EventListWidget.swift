import SwiftUI
import WidgetKit

struct EventListEntry: TimelineEntry {
    let date: Date
    let events: [Event]
}

struct EventListProvider: TimelineProvider {
    func placeholder(in context: Context) -> EventListEntry {
        EventListEntry(date: .now, events: Event.samples)
    }

    func getSnapshot(in context: Context, completion: @escaping (EventListEntry) -> Void) {
        let events = EventStore.load()
        completion(EventListEntry(date: .now, events: events.isEmpty && context.isPreview ? Event.samples : events))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<EventListEntry>) -> Void) {
        let events = EventStore.load()
        let entries = WidgetSchedule.entryDates().map { EventListEntry(date: $0, events: events) }
        completion(Timeline(entries: entries, policy: .atEnd))
    }
}

struct EventListWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "EventListWidget", provider: EventListProvider()) { entry in
            EventListWidgetView(entry: entry)
        }
        .configurationDisplayName("Event List")
        .description("See your events and their day counts at a glance.")
        .supportedFamilies([.systemMedium, .systemLarge])
    }
}

struct EventListWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: EventListEntry

    private var limit: Int { family == .systemLarge ? 7 : 3 }

    var body: some View {
        let shown = Array(entry.events.prefix(limit))
        Group {
            if shown.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "calendar.badge.plus")
                        .font(.title2)
                    Text("Add an event in Days Since")
                        .font(.caption)
                }
                .foregroundStyle(.secondary)
            } else {
                VStack(spacing: 0) {
                    ForEach(shown) { event in
                        Link(destination: event.deepLink) {
                            row(event)
                        }
                        if event.id != shown.last?.id {
                            Divider()
                        }
                    }
                    if shown.count < limit {
                        Spacer(minLength: 0)
                    }
                }
            }
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }

    private func row(_ event: Event) -> some View {
        let days = event.days(asOf: entry.date)
        return HStack(spacing: 10) {
            EventBadge(event: event, size: 28)
            Text(event.title)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.primary)
                .lineLimit(1)
            Spacer(minLength: 6)
            Text("\(days)")
                .font(.system(.title3, design: .rounded, weight: .bold))
                .foregroundStyle(.primary)
                .monospacedDigit()
            Text(days.dayWord)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(height: 42)
    }
}

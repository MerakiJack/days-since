import AppIntents
import SwiftUI
import WidgetKit

struct EventEntry: TimelineEntry {
    let date: Date
    let event: Event?

    var days: Int { event?.days(asOf: date) ?? 0 }
}

struct SingleEventProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> EventEntry {
        EventEntry(date: .now, event: Event.sample)
    }

    func snapshot(for configuration: SelectEventIntent, in context: Context) async -> EventEntry {
        EventEntry(date: .now, event: resolve(configuration) ?? (context.isPreview ? Event.sample : nil))
    }

    func timeline(for configuration: SelectEventIntent, in context: Context) async -> Timeline<EventEntry> {
        let event = resolve(configuration)
        let entries = WidgetSchedule.entryDates().map { EventEntry(date: $0, event: event) }
        return Timeline(entries: entries, policy: .atEnd)
    }

    /// The event picked in "Edit Widget", or the first event if none is picked
    /// (or the picked one was deleted).
    private func resolve(_ configuration: SelectEventIntent) -> Event? {
        let events = EventStore.load()
        if let id = configuration.event?.id, let match = events.first(where: { $0.id == id }) {
            return match
        }
        return events.first
    }
}

struct SingleEventWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: "SingleEventWidget",
            intent: SelectEventIntent.self,
            provider: SingleEventProvider()
        ) { entry in
            SingleEventWidgetView(entry: entry)
        }
        .configurationDisplayName("Days Since")
        .description("Count the days since one event.")
        .supportedFamilies([.systemSmall, .accessoryCircular, .accessoryRectangular, .accessoryInline])
    }
}

struct SingleEventWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: EventEntry

    var body: some View {
        content
            .widgetURL(entry.event?.deepLink)
    }

    @ViewBuilder
    private var content: some View {
        switch family {
        case .accessoryCircular:
            circular
        case .accessoryRectangular:
            rectangular
        case .accessoryInline:
            inline
        default:
            small
        }
    }

    // MARK: Home Screen

    @ViewBuilder
    private var small: some View {
        if let event = entry.event {
            VStack(alignment: .leading, spacing: 0) {
                Image(systemName: event.symbol)
                    .font(.title3.weight(.semibold))
                Spacer(minLength: 0)
                Text("\(entry.days)")
                    .font(.system(size: 54, weight: .bold, design: .rounded))
                    .minimumScaleFactor(0.4)
                    .lineLimit(1)
                    .contentTransition(.numericText())
                Text("\(entry.days.dayWord) since")
                    .font(.caption.weight(.medium))
                    .opacity(0.85)
                Text(event.title)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .containerBackground(Theme.color(event.colorName).gradient, for: .widget)
        } else {
            VStack(spacing: 8) {
                Image(systemName: "calendar.badge.plus")
                    .font(.title2)
                Text("Add an event in Days Since")
                    .font(.caption)
                    .multilineTextAlignment(.center)
            }
            .foregroundStyle(.secondary)
            .containerBackground(.fill.tertiary, for: .widget)
        }
    }

    // MARK: Lock Screen

    private var circular: some View {
        ZStack {
            AccessoryWidgetBackground()
            if entry.event != nil {
                VStack(spacing: -2) {
                    Text("\(entry.days)")
                        .font(.system(.title2, design: .rounded, weight: .bold))
                        .minimumScaleFactor(0.5)
                        .lineLimit(1)
                    Text(entry.days.dayWord)
                        .font(.system(size: 10, weight: .medium))
                }
                .padding(.horizontal, 4)
            } else {
                Image(systemName: "calendar.badge.plus")
            }
        }
        .containerBackground(for: .widget) { Color.clear }
    }

    private var rectangular: some View {
        VStack(alignment: .leading, spacing: 1) {
            if let event = entry.event {
                Label(event.title, systemImage: event.symbol)
                    .font(.headline)
                    .lineLimit(1)
                    .widgetAccentable()
                Text("\(entry.days) \(entry.days.dayWord)")
                    .font(.system(.title3, design: .rounded, weight: .bold))
                Text("since \(event.startDate.formatted(date: .abbreviated, time: .omitted))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                Text("No event")
                    .font(.headline)
                Text("Add one in Days Since")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .containerBackground(for: .widget) { Color.clear }
    }

    @ViewBuilder
    private var inline: some View {
        if let event = entry.event {
            Label("\(event.title): \(entry.days) \(entry.days.dayWord)", systemImage: event.symbol)
        } else {
            Text("No event")
        }
    }
}

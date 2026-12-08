import AppIntents
import WidgetKit

/// An event as it appears in the widget's "Edit Widget" picker.
struct EventEntity: AppEntity {
    let id: UUID
    let title: String

    init(_ event: Event) {
        id = event.id
        title = event.title
    }

    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Event"
    static let defaultQuery = EventQuery()

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(title)")
    }
}

struct EventQuery: EntityQuery {
    func entities(for identifiers: [UUID]) async throws -> [EventEntity] {
        EventStore.load()
            .filter { identifiers.contains($0.id) }
            .map { EventEntity($0) }
    }

    func suggestedEntities() async throws -> [EventEntity] {
        EventStore.load().map { EventEntity($0) }
    }

    func defaultResult() async -> EventEntity? {
        EventStore.load().first.map { EventEntity($0) }
    }
}

struct SelectEventIntent: WidgetConfigurationIntent {
    static let title: LocalizedStringResource = "Choose Event"
    static let description = IntentDescription("Choose which event this widget counts from.")

    @Parameter(title: "Event")
    var event: EventEntity?
}

import Foundation

/// Reads and writes the event list as a single JSON file.
///
/// The file lives in the App Group container so the app and the widget
/// extension see the same data. If the App Group isn't available (for example,
/// signing isn't set up yet), it falls back to the app's own Documents folder:
/// the app still works, but widgets won't see its events.
enum EventStore {
    /// Comes from the `APP_GROUP_ID` build setting via each target's Info.plist.
    static let appGroupID: String? = {
        let value = Bundle.main.object(forInfoDictionaryKey: "AppGroupID") as? String
        return (value?.isEmpty ?? true) ? nil : value
    }()

    private static var sharedContainerURL: URL? {
        guard let appGroupID else { return nil }
        return FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupID)
    }

    /// True when the app and widgets are reading the same file.
    static var isShared: Bool { sharedContainerURL != nil }

    static var fileURL: URL {
        let folder = sharedContainerURL
            ?? FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return folder.appendingPathComponent("events.json")
    }

    static func load() -> [Event] {
        guard let data = try? Data(contentsOf: fileURL) else { return [] }
        return (try? JSONDecoder().decode([Event].self, from: data)) ?? []
    }

    static func save(_ events: [Event]) throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        let data = try encoder.encode(events)
        try data.write(to: fileURL, options: .atomic)
    }
}

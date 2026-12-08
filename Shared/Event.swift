import Foundation

/// Calendar-day arithmetic. A day "ticks over" at local midnight, so an event
/// started at 11pm reads "1 day" the next morning.
enum DayMath {
    static func days(from start: Date, to end: Date, calendar: Calendar = .current) -> Int {
        let a = calendar.startOfDay(for: start)
        let b = calendar.startOfDay(for: end)
        return max(0, calendar.dateComponents([.day], from: a, to: b).day ?? 0)
    }
}

/// A finished run, recorded when an event is reset.
struct Streak: Codable, Hashable, Identifiable {
    var id = UUID()
    var start: Date
    var end: Date

    var days: Int { DayMath.days(from: start, to: end) }
}

struct Event: Codable, Hashable, Identifiable {
    var id = UUID()
    var title: String
    var startDate: Date
    var symbol: String = "calendar"
    var colorName: String = "blue"
    var history: [Streak] = []

    /// Whole calendar days since `startDate`.
    func days(asOf now: Date = .now) -> Int {
        DayMath.days(from: startDate, to: now)
    }

    /// Longest run so far, counting the current one.
    func bestDays(asOf now: Date = .now) -> Int {
        max(days(asOf: now), history.map(\.days).max() ?? 0)
    }

    /// Opens this event in the app (used by widgets).
    var deepLink: URL {
        URL(string: "dayssince://event/\(id.uuidString)")!
    }

    static func id(fromDeepLink url: URL) -> UUID? {
        guard url.scheme == "dayssince", url.host == "event" else { return nil }
        return UUID(uuidString: url.lastPathComponent)
    }

    /// Placeholder content for widget previews.
    static let sample = Event(
        title: "Fresh start",
        startDate: Calendar.current.date(byAdding: .day, value: -42, to: .now) ?? .now,
        symbol: "leaf.fill",
        colorName: "green"
    )

    static let samples: [Event] = [
        sample,
        Event(
            title: "Last coffee",
            startDate: Calendar.current.date(byAdding: .day, value: -7, to: .now) ?? .now,
            symbol: "cup.and.saucer.fill",
            colorName: "orange"
        ),
        Event(
            title: "Started running",
            startDate: Calendar.current.date(byAdding: .day, value: -120, to: .now) ?? .now,
            symbol: "figure.run",
            colorName: "blue"
        ),
    ]
}

import SwiftUI
import WidgetKit

@main
struct DaysSinceWidgetBundle: WidgetBundle {
    var body: some Widget {
        SingleEventWidget()
        EventListWidget()
    }
}

enum WidgetSchedule {
    /// Now, plus each of the next few midnights, so the count rolls over on
    /// time without the app having to run.
    static func entryDates(from now: Date = .now, days: Int = 7) -> [Date] {
        let calendar = Calendar.current
        var dates = [now]
        var day = calendar.startOfDay(for: now)
        for _ in 0..<days {
            guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
            dates.append(next)
            day = next
        }
        return dates
    }
}

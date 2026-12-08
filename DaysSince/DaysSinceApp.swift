import SwiftUI

@main
struct DaysSinceApp: App {
    @State private var model = AppModel()

    var body: some Scene {
        WindowGroup {
            EventListView()
                .environment(model)
        }
    }
}

import SwiftUI

/// The colors and icons an event can use. Stored by name so the saved JSON
/// stays readable and stable.
enum Theme {
    static let colorNames = [
        "blue", "teal", "green", "brown", "orange", "red", "pink", "purple", "indigo", "gray",
    ]

    static func color(_ name: String) -> Color {
        switch name {
        case "teal": return .teal
        case "green": return .green
        case "brown": return .brown
        case "orange": return .orange
        case "red": return .red
        case "pink": return .pink
        case "purple": return .purple
        case "indigo": return .indigo
        case "gray": return .gray
        default: return .blue
        }
    }

    static let symbols = [
        "calendar", "star.fill", "heart.fill", "flame.fill", "leaf.fill", "bolt.fill",
        "drop.fill", "moon.fill", "sparkles", "trophy.fill", "checkmark.seal.fill", "figure.run",
        "dumbbell.fill", "bed.double.fill", "book.fill", "fork.knife", "cup.and.saucer.fill", "wineglass.fill",
        "smoke.fill", "pills.fill", "gamecontroller.fill", "iphone", "cart.fill", "dollarsign.circle.fill",
    ]
}

extension Int {
    /// "day" or "days", matching the count.
    var dayWord: String { self == 1 ? "day" : "days" }
}

/// The round colored icon shown next to an event.
struct EventBadge: View {
    let event: Event
    var size: CGFloat = 40

    var body: some View {
        Image(systemName: event.symbol)
            .font(.system(size: size * 0.45, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(Theme.color(event.colorName).gradient, in: Circle())
            .accessibilityHidden(true)
    }
}

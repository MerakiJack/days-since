import SwiftUI

/// Add a new event (`event == nil`) or edit an existing one.
struct EventEditorView: View {
    let event: Event?

    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss

    @State private var title: String
    @State private var startDate: Date
    @State private var symbol: String
    @State private var colorName: String

    init(event: Event?) {
        self.event = event
        _title = State(initialValue: event?.title ?? "")
        _startDate = State(initialValue: event?.startDate ?? .now)
        _symbol = State(initialValue: event?.symbol ?? "calendar")
        _colorName = State(initialValue: event?.colorName ?? "blue")
    }

    private var trimmedTitle: String {
        title.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Name (for example, Quit smoking)", text: $title)
                    DatePicker(
                        "Start date",
                        selection: $startDate,
                        in: ...Date.now,
                        displayedComponents: .date
                    )
                }

                Section("Color") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 14) {
                        ForEach(Theme.colorNames, id: \.self) { name in
                            Button {
                                colorName = name
                            } label: {
                                Circle()
                                    .fill(Theme.color(name).gradient)
                                    .frame(width: 38, height: 38)
                                    .overlay {
                                        if name == colorName {
                                            Image(systemName: "checkmark")
                                                .font(.footnote.bold())
                                                .foregroundStyle(.white)
                                        }
                                    }
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(name.capitalized)
                            .accessibilityAddTraits(name == colorName ? .isSelected : [])
                        }
                    }
                    .padding(.vertical, 6)
                }

                Section("Icon") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6), spacing: 12) {
                        ForEach(Theme.symbols, id: \.self) { name in
                            let isSelected = name == symbol
                            Button {
                                symbol = name
                            } label: {
                                Image(systemName: name)
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundStyle(isSelected ? Color.white : Color.primary)
                                    .frame(width: 42, height: 42)
                                    .background(
                                        isSelected ? Theme.color(colorName) : Color(uiColor: .tertiarySystemFill),
                                        in: RoundedRectangle(cornerRadius: 10)
                                    )
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(name)
                            .accessibilityAddTraits(isSelected ? .isSelected : [])
                        }
                    }
                    .padding(.vertical, 6)
                }
            }
            .navigationTitle(event == nil ? "New Event" : "Edit Event")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .disabled(trimmedTitle.isEmpty)
                }
            }
        }
    }

    private func save() {
        if var existing = event {
            existing.title = trimmedTitle
            existing.startDate = startDate
            existing.symbol = symbol
            existing.colorName = colorName
            model.update(existing)
        } else {
            model.add(Event(title: trimmedTitle, startDate: startDate, symbol: symbol, colorName: colorName))
        }
        dismiss()
    }
}

import SwiftUI

struct WaitScreen: View {
    @Environment(Model.self) private var model
    private static let choices = [0, 1, 5, 15, 30, 60]

    var body: some View {
        Form {
            Picker("Wait", selection: Binding { Int(model.plan.wait / 60) } set: { minutes in
                model.change { _ = $0.setWait(Double(minutes) * 60, at: .now) }
            }) {
                ForEach(Self.choices, id: \.self) { minutes in
                    Text(minutes == 0 ? "None" : "\(minutes) min").tag(minutes)
                }
            }
            .pickerStyle(.inline)
            Toggle("Block websites", isOn: Binding { model.plan.blocksWebsites } set: { blocks in
                model.change { _ = $0.setBlocksWebsites(blocks, at: .now) }
            })
            .tint(.green)
        }
        .navigationTitle("Settings")
        .closesWhenDumb()
    }
}

struct ScheduleScreen: View {
    @Environment(Model.self) private var model
    @State private var edited: Period?

    var body: some View {
        List {
            ForEach(model.plan.periods) { period in
                Button { edited = period } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(TimeOfDay.text(period.start)) – \(TimeOfDay.text(period.end))").font(.title3)
                        Text(Weekdays.text(period.days)).font(.subheadline).foregroundStyle(.secondary)
                    }
                }
            }
            .onDelete { places in
                var periods = model.plan.periods
                periods.remove(atOffsets: places)
                model.setPeriods(periods)
            }
        }
        .foregroundStyle(.primary)
        .navigationTitle("Schedule")
        .toolbar {
            Button("Add", systemImage: "plus") {
                edited = Period(days: [2, 3, 4, 5, 6], start: 9 * 60, end: 17 * 60)
            }
        }
        .sheet(item: $edited) { PeriodScreen(period: $0) }
        .closesWhenDumb()
    }
}

private struct PeriodScreen: View {
    @Environment(Model.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State var period: Period

    var body: some View {
        NavigationStack {
            Form {
                DatePicker("From", selection: TimeOfDay.binding($period.start), displayedComponents: .hourAndMinute)
                DatePicker("To", selection: TimeOfDay.binding($period.end), displayedComponents: .hourAndMinute)
                Section {
                    ForEach(Weekdays.inOrder, id: \.self) { day in
                        Button {
                            period.days.formSymmetricDifference([day])
                        } label: {
                            HStack {
                                Text(Calendar.current.weekdaySymbols[day - 1])
                                Spacer()
                                if period.days.contains(day) { Image(systemName: "checkmark") }
                            }
                            .contentShape(Rectangle())
                        }
                        .foregroundStyle(.primary)
                        .accessibilityAddTraits(period.days.contains(day) ? .isSelected : [])
                    }
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        var periods = model.plan.periods
                        if let place = periods.firstIndex(where: { $0.id == period.id }) {
                            periods[place] = period
                        } else {
                            periods.append(period)
                        }
                        dismiss()
                        model.setPeriods(periods)
                    }
                    .disabled(!period.isValid)
                }
            }
        }
    }
}

/// The apps the widget lists, in its order.
struct WidgetScreen: View {
    @Environment(Model.self) private var model
    @State private var isNaming = false
    @State private var name = ""
    @State private var address = ""

    var body: some View {
        @Bindable var model = model
        let left = Shortcut.known.filter { known in !model.shortcuts.contains { $0.id == known.id } }
        List {
            Section {
                ForEach(model.shortcuts) { Text($0.name) }
                    .onMove { model.shortcuts.move(fromOffsets: $0, toOffset: $1) }
                    .onDelete { model.shortcuts.remove(atOffsets: $0) }
            }
            if model.shortcuts.count < Shortcut.most {
                Section("Add") {
                    // An id of its own here: taken for the same row moved up, it would have no way to be removed.
                    ForEach(left, id: \.address) { shortcut in
                        Button(shortcut.name) { model.shortcuts.append(shortcut) }
                    }
                    Button("Other…") { isNaming = true }
                }
            }
        }
        .foregroundStyle(.primary)
        .environment(\.editMode, .constant(.active))
        .navigationTitle("Home screen")
        .alert("Other app", isPresented: $isNaming) {
            TextField("Name", text: $name)
            TextField("Address, like spotify:", text: $address)
                .textInputAutocapitalization(.never).autocorrectionDisabled()
            Button("Cancel", role: .cancel) { (name, address) = ("", "") }
            Button("Add") {
                let shortcut = Shortcut(name: name.trimmingCharacters(in: .whitespaces), address: address)
                if shortcut.url == nil || shortcut.name.isEmpty {
                    model.problem = "An app needs a name and an address with a colon, like spotify:"
                } else {
                    model.shortcuts.append(shortcut)
                }
                (name, address) = ("", "")
            }
        }
    }
}

private struct ClosesWhenDumb: ViewModifier {
    @Environment(Model.self) private var model
    @Environment(\.dismiss) private var dismiss

    func body(content: Content) -> some View {
        content.onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { _ in
            if model.isDumb { dismiss() }
        }
    }
}

private extension View {
    /// Leaves a screen of settings when a period begins.
    func closesWhenDumb() -> some View { modifier(ClosesWhenDumb()) }
}

/// Minutes after midnight, as the phone writes a time of day.
enum TimeOfDay {
    static func date(_ minutes: Int) -> Date {
        Calendar.current.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: .now) ?? .now
    }

    static func text(_ minutes: Int) -> String {
        date(minutes).formatted(date: .omitted, time: .shortened)
    }

    static func binding(_ minutes: Binding<Int>) -> Binding<Date> {
        Binding { date(minutes.wrappedValue) } set: { date in
            let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
            minutes.wrappedValue = (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
        }
    }
}

enum Weekdays {
    /// The days from the first of the week where the phone is.
    static var inOrder: [Int] {
        (0..<7).map { (Calendar.current.firstWeekday - 1 + $0) % 7 + 1 }
    }

    static func text(_ days: Set<Int>) -> String {
        if days.count == 7 { return String(localized: "Every day") }
        return inOrder.filter(days.contains).map { Calendar.current.shortWeekdaySymbols[$0 - 1] }
            .joined(separator: " ")
    }
}

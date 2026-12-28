import FamilyControls
import SwiftUI

struct WelcomeScreen: View {
    @Environment(Model.self) private var model

    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            Text(AppName.shown).font(.largeTitle.weight(.light))
            Spacer()
            Button("Allow Screen Time") { Task { await model.askPermission() } }
                .buttonStyle(WideButton())
        }
        .padding()
        .problem(model)
    }
}

struct HomeScreen: View {
    @Environment(Model.self) private var model
    @State private var isPicking = false

    var body: some View {
        @Bindable var model = model
        NavigationStack {
            // A period can begin or end, and the wait run out, while this is on the screen.
            TimelineView(.periodic(from: .now, by: 1)) { context in
                let isDumb = model.plan.isBlocking(at: context.date)
                ScrollView {
                    VStack(spacing: 0) {
                        Switch(date: context.date, isDumb: isDumb)
                            .containerRelativeFrame(.vertical) { height, _ in height * 0.55 }
                        Group {
                            Button { isPicking = true } label: { Row("Allowed apps", locked: isDumb) }
                            NavigationLink { ScheduleScreen() } label: { Row("Schedule", locked: isDumb) }
                            NavigationLink { WaitScreen() } label: { Row("Settings", locked: isDumb) }
                        }
                        .disabled(isDumb)
                        NavigationLink { WidgetScreen() } label: { Row("Home screen") }
                    }
                    .padding(.horizontal)
                }
                .onChange(of: isDumb) { model.refresh() }
            }
            .buttonStyle(.plain)
        }
        .familyActivityPicker(isPresented: $isPicking, selection: $model.allowed)
        .problem(model)
    }
}

/// On or off, and the way from one to the other.
private struct Switch: View {
    @Environment(Model.self) private var model
    let date: Date
    let isDumb: Bool
    @ScaledMetric(relativeTo: .largeTitle) private var size = 96.0
    /// The height of a button, twice over with the gap between, so that the word above stays where it is.
    @ScaledMetric private var room = 124.0

    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            Text(isDumb ? "On" : "Off")
                .font(.system(size: size, weight: .ultraLight))
                .minimumScaleFactor(0.5)
                .lineLimit(1)
                .accessibilityIdentifier("state")
            Spacer()
            VStack(spacing: 20) { ways }.frame(minHeight: room, alignment: .bottom)
        }
        .padding(.bottom, 32)
    }

    @ViewBuilder private var ways: some View {
        if !isDumb {
            Button("Turn on") { model.change { $0.turnOn() } }.buttonStyle(WideButton())
        } else {
            switch model.plan.exit(at: date) {
            case .notAsked:
                Button("Turn off") { model.change { $0.askToTurnOff(at: .now) } }
                    .buttonStyle(WideButton(isQuiet: true))
            case .waiting(let until):
                Text(Duration.seconds(until.timeIntervalSince(date).rounded(.up)),
                     format: .time(pattern: .minuteSecond))
                    .font(.title.weight(.light)).monospacedDigit()
                    .accessibilityIdentifier("wait")
                stay
            case .open:
                Button("Turn off now") { model.change { _ = $0.turnOff(at: .now) } }
                    .buttonStyle(WideButton(isQuiet: true))
                stay
            }
        }
    }

    private var stay: some View {
        Button("Stay on") { model.change { $0.stay() } }.buttonStyle(WideButton())
    }
}

private struct Row: View {
    let title: LocalizedStringKey
    let locked: Bool

    init(_ title: LocalizedStringKey, locked: Bool = false) {
        (self.title, self.locked) = (title, locked)
    }

    var body: some View {
        HStack {
            Text(title)
            Spacer()
            Image(systemName: locked ? "lock" : "chevron.right").font(.footnote).foregroundStyle(.secondary)
        }
        .opacity(locked ? 0.5 : 1)
        .padding(.vertical, 16)
        .contentShape(Rectangle())
        .overlay(alignment: .top) { Rectangle().fill(.white.opacity(0.2)).frame(height: 0.5) }
    }
}

struct WideButton: ButtonStyle {
    var isQuiet = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(isQuiet ? Color.white : .black)
            .frame(maxWidth: 420, minHeight: 52)
            .background(isQuiet ? Color.white.opacity(0.14) : .white, in: .capsule)
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

/// The name the app goes by, set in Config.
enum AppName {
    static let shown = Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String ?? ""
}

extension View {
    func problem(_ model: Model) -> some View {
        alert(model.problem ?? "", isPresented: Binding { model.problem != nil } set: { if !$0 { model.problem = nil } }) {
            Button("OK") {}
        }
    }
}

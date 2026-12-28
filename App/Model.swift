import FamilyControls
import Observation
import SwiftUI
import WidgetKit

/// What the screens show and change. Every change is kept and applied at once.
@MainActor @Observable
final class Model {
    private(set) var plan: Plan
    private(set) var isAllowed = false
    /// What the system said when it could not do as asked.
    var problem: String?

    var shortcuts: [Shortcut] {
        didSet {
            storage.shortcuts = shortcuts
            WidgetCenter.shared.reloadAllTimelines()
        }
    }

    var allowed: FamilyActivitySelection {
        didSet {
            guard allowed != oldValue else { return }
            guard !isDumb else { return allowed = oldValue }
            if allowed.applicationTokens.count > Blocker.mostAllowed {
                problem = "Up to \(Blocker.mostAllowed) apps can be allowed."
                return allowed = oldValue
            }
            storage.allowed = allowed
        }
    }

    private let storage = Storage()
    private let blocker = Blocker()

    init() {
        #if DEBUG
        Trial.start(storage)
        #endif
        plan = storage.plan
        shortcuts = storage.shortcuts
        allowed = storage.allowed
        refresh()
    }

    var isDumb: Bool { plan.isBlocking(at: .now) }

    /// Reads the permission again, and puts the block back as it should be: a period may have begun or ended.
    func refresh() {
        isAllowed = AuthorizationCenter.shared.authorizationStatus == .approved
        #if DEBUG
        if Trial.isOn { isAllowed = true }
        #endif
        if isAllowed { blocker.apply(storage) }
    }

    func askPermission() async {
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
        } catch {
            problem = error.localizedDescription
        }
        refresh()
    }

    /// Changes the plan, keeps it and applies it.
    @discardableResult
    func change<Result>(_ change: (inout Plan) -> Result) -> Result {
        let result = change(&plan)
        storage.plan = plan
        blocker.apply(storage)
        return result
    }

    func setPeriods(_ periods: [Period]) {
        let old = plan.periods
        guard change({ $0.setPeriods(periods, at: .now) }) else {
            problem = "That is more than iOS can schedule."
            return
        }
        do {
            #if DEBUG
            if Trial.isOn { return }
            #endif
            try blocker.schedule(periods)
        } catch {
            problem = error.localizedDescription
            change { $0.setPeriods(old, at: .now) }
            try? blocker.schedule(old)
        }
    }
}

#if DEBUG
/// A run without Screen Time, for the simulator and the tests: `JUSTAPHONE_TRIAL` holds the wait in seconds, and
/// everything starts afresh. Not in the release.
enum Trial {
    static let wait = ProcessInfo.processInfo.environment["JUSTAPHONE_TRIAL"].flatMap(Double.init)
    static var isOn: Bool { wait != nil }

    static func start(_ storage: Storage) {
        guard let wait else { return }
        for key in ["plan", "shortcuts", "allowed"] { storage.defaults.removeObject(forKey: key) }
        var plan = Plan()
        plan.setWait(wait, at: .now)
        storage.plan = plan
    }
}
#endif

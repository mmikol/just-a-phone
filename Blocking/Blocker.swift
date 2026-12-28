import DeviceActivity
import FamilyControls
import Foundation
import ManagedSettings

extension Storage {
    /// The apps that stay open while the phone is dumb, as the system's picker gave them: tokens only the system can
    /// read.
    var allowed: FamilyActivitySelection {
        get { read("allowed") ?? FamilyActivitySelection(includeEntireCategory: true) }
        nonmutating set { write(newValue, "allowed") }
    }
}

/// Blocks apps through Screen Time.
struct Blocker {
    /// The system takes no more exceptions than this; with one more it blocks nothing at all.
    static let mostAllowed = 50

    private let store = ManagedSettingsStore(named: .init("justaphone"))

    /// Makes the phone dumb or not, as `storage` says it is to be at `date`.
    func apply(_ storage: Storage = Storage(), at date: Date = .now) {
        let plan = storage.plan
        guard plan.isBlocking(at: date) else { return store.clearAllSettings() }
        store.shield.applicationCategories = .all(except: Set(storage.allowed.applicationTokens.prefix(Self.mostAllowed)))
        store.shield.webDomainCategories = plan.blocksWebsites ? .all() : nil
    }

    /// Has the system wake the scheduler at the start and the end of every period.
    func schedule(_ periods: [Period]) throws {
        let center = DeviceActivityCenter()
        center.stopMonitoring()
        for stretch in periods.flatMap(\.stretches) {
            try center.startMonitoring(DeviceActivityName(stretch.name), during: DeviceActivitySchedule(
                intervalStart: stretch.start, intervalEnd: stretch.end, repeats: true))
        }
    }
}

import DeviceActivity
import Foundation

/// Woken by the system when a period starts or ends, whether or not Just a Phone is open.
final class Monitor: DeviceActivityMonitor {
    /// The system may call a little early; what is to hold is what holds just after.
    private var soon: Date { .now + 30 }

    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        Blocker().apply(at: soon)
    }

    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        Blocker().apply(at: soon)
    }
}

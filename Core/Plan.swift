import Foundation

/// When the phone is dumb, and how it is let out of it. Turning it off takes two steps with a wait between them:
/// asking, and, once the wait is over, turning off.
public struct Plan: Codable, Hashable, Sendable {
    /// How long after the wait it can still be turned off, in seconds, before it has to be asked for again.
    public static let chance: TimeInterval = 10 * 60
    /// How many stretches Apple's scheduler watches at once.
    public static let mostStretches = 20

    /// Turned on by hand.
    public private(set) var isOn = false
    public private(set) var periods: [Period] = []
    /// How long turning off takes, in seconds.
    public private(set) var wait: TimeInterval = 5 * 60
    public private(set) var blocksWebsites = true
    /// When turning off was asked for.
    public private(set) var askedAt: Date?
    /// Until when the periods are let off, after turning off during one.
    public private(set) var freeUntil: Date?

    public init() {}

    public func isBlocking(at date: Date, in calendar: Calendar = .current) -> Bool {
        if isOn { return true }
        if let freeUntil, date < freeUntil { return false }
        return periods.contains { $0.end(around: date, in: calendar) != nil }
    }

    // MARK: Turning on and off

    public mutating func turnOn() {
        isOn = true
        askedAt = nil
        freeUntil = nil
    }

    public mutating func askToTurnOff(at date: Date) {
        askedAt = date
    }

    public mutating func stay() {
        askedAt = nil
    }

    /// Where turning off stands.
    public enum Exit: Hashable, Sendable {
        case notAsked
        case waiting(until: Date)
        case open(until: Date)
    }

    public func exit(at date: Date) -> Exit {
        // Asked for in the future is a clock that was set back since: it has to be asked for again.
        guard let askedAt, date >= askedAt else { return .notAsked }
        let opens = askedAt + wait
        if date < opens { return .waiting(until: opens) }
        let shuts = opens + Self.chance
        return date < shuts ? .open(until: shuts) : .notAsked
    }

    /// Turns off if the wait is over. During a period, the phone is free until no period runs any more.
    @discardableResult
    public mutating func turnOff(at date: Date, in calendar: Calendar = .current) -> Bool {
        guard case .open = exit(at: date) else { return false }
        isOn = false
        askedAt = nil
        var until: Date?
        // Periods can run into each other; those of a whole week could do so for ever, so a week is the most.
        while let end = periods.compactMap({ $0.end(around: until ?? date, in: calendar) }).max(),
              end < date + 7 * 24 * 3600 {
            until = end
        }
        freeUntil = until ?? periods.compactMap { $0.end(around: date, in: calendar) }.max()
        return true
    }

    // MARK: Settings, which stay as they are while the phone is dumb

    /// Changes the periods. False, with nothing changed, while the phone is dumb or where the scheduler cannot
    /// take them.
    @discardableResult
    public mutating func setPeriods(_ new: [Period], at date: Date, in calendar: Calendar = .current) -> Bool {
        guard !isBlocking(at: date, in: calendar), new.allSatisfy(\.isValid),
              new.flatMap(\.stretches).count <= Self.mostStretches else { return false }
        periods = new
        freeUntil = nil
        return true
    }

    @discardableResult
    public mutating func setWait(_ seconds: TimeInterval, at date: Date, in calendar: Calendar = .current) -> Bool {
        guard !isBlocking(at: date, in: calendar), seconds >= 0 else { return false }
        wait = seconds
        return true
    }

    @discardableResult
    public mutating func setBlocksWebsites(_ blocks: Bool, at date: Date, in calendar: Calendar = .current) -> Bool {
        guard !isBlocking(at: date, in: calendar) else { return false }
        blocksWebsites = blocks
        return true
    }
}

/// A stretch as the system's scheduler repeats it: every day, or every week on one day.
public struct Stretch: Hashable, Sendable {
    public let name: String
    public let start: DateComponents
    public let end: DateComponents
}

public extension Period {
    /// One stretch for every day of the week together, or else one for each day.
    var stretches: [Stretch] {
        func time(_ minutes: Int, _ weekday: Int?) -> DateComponents {
            var parts = DateComponents(hour: minutes / 60, minute: minutes % 60)
            parts.weekday = weekday
            return parts
        }
        if days.count == 7 { return [Stretch(name: "\(id)", start: time(start, nil), end: time(end, nil))] }
        return days.sorted().map { day in
            let last = end <= start ? day % 7 + 1 : day
            return Stretch(name: "\(id).\(day)", start: time(start, day), end: time(end, last))
        }
    }
}

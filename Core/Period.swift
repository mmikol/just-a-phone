import Foundation

/// A stretch of the day, on some days of the week, during which the phone is dumb. One that ends no later than it
/// starts runs past midnight into the next day.
public struct Period: Codable, Hashable, Identifiable, Sendable {
    /// Apple's scheduler takes nothing shorter, in minutes.
    public static let shortest = 15

    public var id = UUID()
    /// The days it starts on, as `Calendar` numbers them: 1 is Sunday.
    public var days: Set<Int>
    /// Minutes after midnight.
    public var start: Int
    public var end: Int

    public init(days: Set<Int>, start: Int, end: Int) {
        (self.days, self.start, self.end) = (days, start, end)
    }

    /// How long it lasts by the clock, in minutes.
    public var length: Int {
        (end - start + 24 * 60) % (24 * 60)
    }

    public var isValid: Bool {
        !days.isEmpty && length >= Self.shortest
    }

    /// When the stretch that `date` falls in ends, or nil outside it. The end itself is outside.
    public func end(around date: Date, in calendar: Calendar) -> Date? {
        guard isValid else { return nil }
        let today = calendar.startOfDay(for: date)
        for back in [0, 1] {
            guard let day = calendar.date(byAdding: .day, value: -back, to: today),
                  days.contains(calendar.component(.weekday, from: day)),
                  let from = Self.time(start, on: day, in: calendar),
                  let lastDay = calendar.date(byAdding: .day, value: end <= start ? 1 : 0, to: day),
                  let until = Self.time(end, on: lastDay, in: calendar)
            else { continue }
            if date >= from, date < until { return until }
        }
        return nil
    }

    private static func time(_ minutes: Int, on day: Date, in calendar: Calendar) -> Date? {
        calendar.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: day)
    }
}

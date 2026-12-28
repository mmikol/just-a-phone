import Foundation
import Testing
@testable import JustAPhoneCore

/// Chicago, where the clocks change on 8 March and 1 November 2026.
let calendar: Calendar = {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "America/Chicago")!
    return calendar
}()

/// A time in 2026.
func at(_ month: Int, _ day: Int, _ hour: Int, _ minute: Int = 0, _ second: Int = 0) -> Date {
    calendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: hour, minute: minute, second: second))!
}

@Suite struct PeriodTests {
    /// Monday to Friday, nine to five. 1 June 2026 is a Monday.
    let work = Period(days: [2, 3, 4, 5, 6], start: 9 * 60, end: 17 * 60)
    let night = Period(days: [6], start: 22 * 60, end: 7 * 60)

    @Test func itRunsFromItsStartUpToItsEnd() {
        #expect(work.end(around: at(6, 1, 8, 59, 59), in: calendar) == nil)
        #expect(work.end(around: at(6, 1, 9), in: calendar) == at(6, 1, 17))
        #expect(work.end(around: at(6, 1, 16, 59, 59), in: calendar) == at(6, 1, 17))
        #expect(work.end(around: at(6, 1, 17), in: calendar) == nil)
    }

    @Test func itRunsOnItsOwnDaysOnly() {
        #expect(work.end(around: at(6, 5, 12), in: calendar) != nil)
        #expect(work.end(around: at(6, 6, 12), in: calendar) == nil)
        #expect(work.end(around: at(6, 7, 12), in: calendar) == nil)
    }

    @Test func aNightRunsIntoTheNextDay() {
        #expect(night.end(around: at(6, 5, 23), in: calendar) == at(6, 6, 7))
        #expect(night.end(around: at(6, 6, 6, 59), in: calendar) == at(6, 6, 7))
        #expect(night.end(around: at(6, 6, 7), in: calendar) == nil)
        #expect(night.end(around: at(6, 5, 6), in: calendar) == nil)
        #expect(night.end(around: at(6, 6, 23), in: calendar) == nil)
    }

    @Test func itEndsByTheClockWhereTheClocksChange() {
        let saturday = Period(days: [7], start: 22 * 60, end: 7 * 60)
        #expect(saturday.end(around: at(3, 8, 6, 30), in: calendar) == at(3, 8, 7))
        #expect(saturday.end(around: at(11, 1, 6, 30), in: calendar) == at(11, 1, 7))
        #expect(saturday.end(around: at(11, 1, 7), in: calendar) == nil)
    }

    @Test func whatTheSchedulerCannotTakeIsNotValid() {
        #expect(!Period(days: [], start: 0, end: 60).isValid)
        #expect(!Period(days: [2], start: 60, end: 60).isValid)
        #expect(!Period(days: [2], start: 60, end: 74).isValid)
        #expect(Period(days: [2], start: 60, end: 75).isValid)
        #expect(Period(days: [2], start: 23 * 60 + 50, end: 5).isValid)
    }

    @Test func everyDayIsOneStretchAndOtherwiseEachDayIsOne() {
        #expect(Period(days: Set(1...7), start: 0, end: 60).stretches.count == 1)
        #expect(work.stretches.map(\.start.weekday) == [2, 3, 4, 5, 6])
        #expect(work.stretches.map(\.end.weekday) == [2, 3, 4, 5, 6])
        #expect(Set(work.stretches.map(\.name)).count == 5)
    }

    @Test func aStretchPastMidnightEndsOnTheNextDaySaturdayOnSunday() {
        let weekend = Period(days: [6, 7], start: 22 * 60, end: 7 * 60)
        #expect(weekend.stretches.map(\.end.weekday) == [7, 1])
        #expect(weekend.stretches.map(\.end.hour) == [7, 7])
    }
}

import Foundation
import Testing
@testable import JustAPhoneCore

@Suite struct PlanTests {
    let noon = at(6, 1, 12)
    let work = Period(days: [2, 3, 4, 5, 6], start: 9 * 60, end: 17 * 60)

    @Test func itIsOffAtFirstAndOnOnceTurnedOn() {
        var plan = Plan()
        #expect(!plan.isBlocking(at: noon, in: calendar))
        plan.turnOn()
        #expect(plan.isBlocking(at: noon, in: calendar))
    }

    @Test func turningOffTakesTheWholeWait() {
        var plan = Plan()
        plan.turnOn()
        do { let done = plan.turnOff(at: noon, in: calendar); #expect(!done) }
        plan.askToTurnOff(at: noon)
        #expect(plan.exit(at: noon) == .waiting(until: noon + 300))
        do { let done = plan.turnOff(at: noon + 299, in: calendar); #expect(!done) }
        #expect(plan.isBlocking(at: noon + 299, in: calendar))
        #expect(plan.exit(at: noon + 300) == .open(until: noon + 900))
        #expect(plan.isBlocking(at: noon + 300, in: calendar))
        do { let done = plan.turnOff(at: noon + 300, in: calendar); #expect(done) }
        #expect(!plan.isBlocking(at: noon + 300, in: calendar))
        #expect(plan.exit(at: noon + 300) == .notAsked)
    }

    @Test func aChanceNotTakenPasses() {
        var plan = Plan()
        plan.turnOn()
        plan.askToTurnOff(at: noon)
        #expect(plan.exit(at: noon + 900) == .notAsked)
        do { let done = plan.turnOff(at: noon + 900, in: calendar); #expect(!done) }
    }

    @Test func stayingOnTakesTheAskingBack() {
        var plan = Plan()
        plan.turnOn()
        plan.askToTurnOff(at: noon)
        plan.stay()
        do { let done = plan.turnOff(at: noon + 400, in: calendar); #expect(!done) }
    }

    @Test func aClockSetBackDoesNotOpenIt() {
        var plan = Plan()
        plan.turnOn()
        plan.askToTurnOff(at: noon)
        #expect(plan.exit(at: noon - 60) == .notAsked)
    }

    @Test func aPeriodTurnsItOnAndOffByItself() {
        var plan = Plan()
        do { let done = plan.setPeriods([work], at: at(6, 1, 8), in: calendar); #expect(done) }
        #expect(!plan.isBlocking(at: at(6, 1, 8), in: calendar))
        #expect(plan.isBlocking(at: noon, in: calendar))
        #expect(!plan.isBlocking(at: at(6, 1, 17), in: calendar))
    }

    @Test func turnedOffDuringAPeriodItIsOffUntilTheNextOne() {
        var plan = Plan()
        plan.setPeriods([work], at: at(6, 1, 8), in: calendar)
        plan.askToTurnOff(at: noon)
        do { let done = plan.turnOff(at: noon + 300, in: calendar); #expect(done) }
        #expect(!plan.isBlocking(at: at(6, 1, 16, 59), in: calendar))
        #expect(plan.isBlocking(at: at(6, 2, 9), in: calendar))
    }

    @Test func periodsThatRunIntoEachOtherAreLetOffTogether() {
        var plan = Plan()
        let evening = Period(days: [2], start: 16 * 60, end: 20 * 60)
        plan.setPeriods([work, evening], at: at(6, 1, 8), in: calendar)
        plan.askToTurnOff(at: noon)
        do { let done = plan.turnOff(at: noon + 300, in: calendar); #expect(done) }
        #expect(!plan.isBlocking(at: at(6, 1, 19), in: calendar))
    }

    /// Two periods that together leave no gap in the week still let go, and come back.
    @Test func periodsWithoutAGapLetGoForAWhile() {
        var plan = Plan()
        let everyDay = Set(1...7)
        plan.setPeriods([Period(days: everyDay, start: 0, end: 12 * 60 + 30)], at: at(6, 1, 13), in: calendar)
        plan.setPeriods(plan.periods + [Period(days: everyDay, start: 12 * 60, end: 0)], at: at(6, 1, 13), in: calendar)
        plan.askToTurnOff(at: at(6, 1, 13))
        do { let done = plan.turnOff(at: at(6, 1, 13, 5), in: calendar); #expect(done) }
        #expect(!plan.isBlocking(at: at(6, 1, 13, 6), in: calendar))
        #expect(plan.isBlocking(at: at(6, 9, 13), in: calendar))
    }

    @Test func turningOnDuringALetOffEndsIt() {
        var plan = Plan()
        plan.setPeriods([work], at: at(6, 1, 8), in: calendar)
        plan.askToTurnOff(at: noon)
        plan.turnOff(at: noon + 300, in: calendar)
        plan.turnOn()
        #expect(plan.isBlocking(at: noon + 301, in: calendar))
    }

    /// Else the wait could be got round by making it nothing.
    @Test func nothingIsLoosenedWhileThePhoneIsDumb() {
        var plan = Plan()
        plan.turnOn()
        let before = plan
        do { let done = plan.setWait(0, at: noon, in: calendar); #expect(!done) }
        do { let done = plan.setPeriods([work], at: noon, in: calendar); #expect(!done) }
        do { let done = plan.setBlocksWebsites(false, at: noon, in: calendar); #expect(!done) }
        #expect(plan == before)
    }

    @Test func moreStretchesThanTheSchedulerTakesAreRefused() {
        var plan = Plan()
        let five = (0..<5).map { _ in work }
        do { let done = plan.setPeriods(five, at: at(6, 6, 12), in: calendar); #expect(!done) }
        do { let done = plan.setPeriods(Array(five.prefix(4)), at: at(6, 6, 12), in: calendar); #expect(done) }
    }

    @Test func itIsKeptAsItWas() throws {
        var plan = Plan()
        plan.setPeriods([work], at: at(6, 1, 8), in: calendar)
        plan.askToTurnOff(at: noon)
        #expect(try JSONDecoder().decode(Plan.self, from: JSONEncoder().encode(plan)) == plan)
    }
}

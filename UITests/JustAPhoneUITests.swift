import XCTest

/// Just a Phone as it is used, in a trial run that blocks nothing and waits four seconds.
final class JustAPhoneUITests: XCTestCase {
    @MainActor private func launch() -> XCUIApplication {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchEnvironment["JUSTAPHONE_TRIAL"] = "4"
        app.launch()
        return app
    }

    @MainActor private func keep(_ name: String) {
        let picture = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        (picture.name, picture.lifetime) = (name, .keepAlways)
        add(picture)
    }

    @MainActor func testTurningOffTakesTheWait() {
        let app = launch()
        XCTAssertEqual(app.staticTexts["state"].label, "Off")
        keep("1-off")
        app.buttons["Turn on"].tap()
        XCTAssertEqual(app.staticTexts["state"].label, "On")
        for row in ["Allowed apps", "Schedule", "Settings"] {
            XCTAssertFalse(app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", row)).firstMatch.isEnabled, row)
        }
        keep("2-on")
        app.buttons["Turn off"].tap()
        XCTAssertTrue(app.staticTexts["wait"].waitForExistence(timeout: 2))
        XCTAssertFalse(app.buttons["Turn off now"].exists)
        keep("3-waiting")
        XCTAssertTrue(app.buttons["Turn off now"].waitForExistence(timeout: 8))
        XCTAssertEqual(app.staticTexts["state"].label, "On")
        keep("4-open")
        app.buttons["Turn off now"].tap()
        XCTAssertEqual(app.staticTexts["state"].label, "Off")
    }

    @MainActor func testStayingOn() {
        let app = launch()
        app.buttons["Turn on"].tap()
        app.buttons["Turn off"].tap()
        app.buttons["Stay on"].tap()
        XCTAssertTrue(app.buttons["Turn off"].waitForExistence(timeout: 2))
        XCTAssertEqual(app.staticTexts["state"].label, "On")
    }

    @MainActor func testTheScreens() throws {
        let app = launch()
        func open(_ row: String) {
            app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", row)).firstMatch.tap()
            XCTAssertTrue(app.navigationBars[row].waitForExistence(timeout: 3), row)
        }
        open("Schedule")
        app.buttons["Add"].tap()
        XCTAssertTrue(app.buttons["Save"].waitForExistence(timeout: 3))
        // Saturday and Sunday alone, so that the test does not begin a period on a weekday.
        for day in ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday"] { app.buttons[day].tap() }
        XCTAssertFalse(app.buttons["Save"].isEnabled)
        let tomorrow = Calendar.current.weekdaySymbols[Calendar.current.component(.weekday, from: .now) % 7]
        app.buttons[tomorrow].tap()
        keep("5-period")
        app.buttons["Save"].tap()
        XCTAssertTrue(app.staticTexts[String(tomorrow.prefix(3))].waitForExistence(timeout: 3))
        keep("6-schedule")
        app.navigationBars.buttons.element(boundBy: 0).tap()

        open("Settings")
        app.buttons["15 min"].tap()
        keep("7-settings")
        app.navigationBars.buttons.element(boundBy: 0).tap()

        open("Home screen")
        app.buttons["Music"].tap()
        sleep(1)
        let removers = app.images.matching(identifier: "minus.circle.fill")
        XCTAssertEqual(removers.count, 5, app.debugDescription)
        keep("8-home-screen")
        app.navigationBars.buttons.element(boundBy: 0).tap()

        try app.performAccessibilityAudit(for: [.contrast, .dynamicType, .hitRegion, .sufficientElementDescription])
    }

    /// Without the permission there is nothing but the way to give it.
    @MainActor func testTheFirstScreenAsksForScreenTime() {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.buttons["Allow Screen Time"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Turn on"].exists)
        keep("0-first")
    }

    /// The widget is put on the home screen by hand, as a person does, and opens an app.
    @MainActor func testTheWidget() {
        _ = launch()
        XCUIDevice.shared.press(.home)
        let home = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        home.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.72)).press(forDuration: 2.5)
        XCTAssertTrue(home.buttons["Edit"].waitForExistence(timeout: 5), home.debugDescription)
        home.buttons["Edit"].tap()
        home.buttons["Add Widget"].tap()
        let search = home.searchFields.firstMatch
        XCTAssertTrue(search.waitForExistence(timeout: 10))
        search.tap()
        search.typeText("Just a Phone")
        let found = home.collectionViews.cells.matching(NSPredicate(format: "label CONTAINS 'Just a Phone'")).firstMatch
        XCTAssertTrue(found.waitForExistence(timeout: 10), home.debugDescription)
        found.tap()
        let add = home.buttons.matching(NSPredicate(format: "label CONTAINS 'Add Widget'")).firstMatch
        XCTAssertTrue(add.waitForExistence(timeout: 10), home.debugDescription)
        sleep(2)
        keep("9-widget-gallery")
        add.tap()
        sleep(2)
        XCUIDevice.shared.press(.home)
        sleep(2)
        keep("9-widget")
        // The home screen says that nothing in a widget can be tapped, so the place is tapped rather than the button.
        let maps = home.buttons["Maps"].firstMatch
        XCTAssertTrue(maps.waitForExistence(timeout: 5), home.debugDescription)
        maps.coordinate(withNormalizedOffset: CGVector(dx: 0.1, dy: 0.5)).tap()
        XCTAssertTrue(XCUIApplication(bundleIdentifier: "com.apple.Maps").wait(for: .runningForeground, timeout: 20))
    }

    @MainActor func testALinkOpensOnlyWhatIsListed() {
        let app = launch()
        app.open(URL(string: "justaphone://open/nothing")!)
        XCTAssertTrue(app.staticTexts["state"].waitForExistence(timeout: 5))
        app.open(URL(string: "justaphone://open/maps")!)
        XCTAssertTrue(XCUIApplication(bundleIdentifier: "com.apple.Maps").wait(for: .runningForeground, timeout: 20))
    }
}

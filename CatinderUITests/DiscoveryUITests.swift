import XCTest

final class DiscoveryUITests: XCTestCase {
    private func launch(_ scenario: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchEnvironment["CATINDER_SCENARIO"] = scenario
        app.launch()
        return app
    }

    private func assertCat(_ id: String, in app: XCUIApplication, file: StaticString = #filePath, line: UInt = #line) {
        let name = app.staticTexts["cat.name"]
        let matchesID = NSPredicate(format: "exists == true AND value == %@", id)
        let displayed = XCTNSPredicateExpectation(predicate: matchesID, object: name)
        XCTAssertEqual(XCTWaiter.wait(for: [displayed], timeout: 10), .completed, file: file, line: line)
        XCTAssertTrue(app.images["cat.image"].exists, file: file, line: line)
    }

    func testNextCyclesThroughAllCats() {
        let app = launch("success")
        assertCat("milo", in: app)
        for id in ["luna", "leo", "milo"] {
            app.buttons["cat.next"].tap()
            assertCat(id, in: app)
        }
    }

    func testLoadingHidesCatAndActions() {
        let app = launch("loading")
        XCTAssertTrue(app.activityIndicators["cat.loading"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.images["cat.image"].exists)
        XCTAssertFalse(app.staticTexts["cat.name"].exists)
        for id in ["cat.next", "cat.retry", "cat.favorite"] {
            let button = app.buttons[id]
            XCTAssertFalse(button.exists && button.isHittable)
        }
    }

    func testRetryAfterFirstFailureShowsMilo() {
        let app = launch("fail-first")
        XCTAssertTrue(app.staticTexts["cat.error"].waitForExistence(timeout: 10))
        app.buttons["cat.retry"].tap()
        assertCat("milo", in: app)
        XCTAssertFalse(app.staticTexts["cat.error"].exists)
    }
}

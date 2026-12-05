import XCTest

final class DiscoveryUITests: XCTestCase {
    private func launch(_ scenario: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchEnvironment["CATINDER_SCENARIO"] = scenario
        app.launchEnvironment["CATINDER_RESET"] = "1"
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

    func testBreedFiltersKeepTheirSequenceAndFavorites() {
        let app = launch("success")
        let selection = app.staticTexts["breed.selection"]
        assertCat("milo", in: app)
        XCTAssertEqual(selection.value as? String, "all")

        app.buttons["breed.tabby"].tap()
        assertCat("milo", in: app)
        XCTAssertEqual(selection.value as? String, "tabby")

        app.buttons["breed.siamese"].tap()
        assertCat("luna", in: app)
        XCTAssertEqual(selection.value as? String, "siamese")
        app.buttons["cat.next"].tap()
        assertCat("luna", in: app)
        app.buttons["cat.favorite"].tap()

        app.buttons["breed.tabby"].tap()
        assertCat("leo", in: app)
        app.buttons["cat.next"].tap()
        assertCat("milo", in: app)
        app.buttons["breed.all"].tap()
        assertCat("luna", in: app)
        app.buttons["nav.favorites"].tap()
        XCTAssertEqual(app.staticTexts["favorite.luna"].value as? String, "luna")
        app.buttons["favorite.remove.luna"].tap()
        XCTAssertTrue(app.staticTexts["favorites.empty"].exists)
    }

    func testBreedSurvivesRelaunchAndResetRestoresAll() {
        let app = launch("success")
        assertCat("milo", in: app)
        app.buttons["breed.tabby"].tap()
        assertCat("milo", in: app)

        app.terminate()
        app.launchEnvironment.removeValue(forKey: "CATINDER_RESET")
        app.launch()
        assertCat("milo", in: app)
        XCTAssertEqual(app.staticTexts["breed.selection"].value as? String, "tabby")
        app.buttons["cat.next"].tap()
        assertCat("leo", in: app)

        app.terminate()
        app.launchEnvironment["CATINDER_RESET"] = "1"
        app.launch()
        assertCat("milo", in: app)
        XCTAssertEqual(app.staticTexts["breed.selection"].value as? String, "all")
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

    func testNavigationDuringLoading() {
        let app = launch("loading")
        let loading = app.activityIndicators["cat.loading"]
        XCTAssertTrue(loading.waitForExistence(timeout: 5))
        app.buttons["nav.favorites"].tap()
        XCTAssertTrue(app.staticTexts["favorites.empty"].waitForExistence(timeout: 5))
        app.buttons["nav.discovery"].tap()
        XCTAssertTrue(loading.waitForExistence(timeout: 5))
    }

    func testFavoritesSurviveRelaunchUntilRemovedOrReset() {
        let app = launch("success")
        assertCat("milo", in: app)
        app.buttons["cat.favorite"].tap()
        app.buttons["cat.next"].tap()
        assertCat("luna", in: app)
        app.buttons["cat.favorite"].tap()

        app.terminate()
        app.launchEnvironment.removeValue(forKey: "CATINDER_RESET")
        app.launch()
        app.buttons["nav.favorites"].tap()
        let milo = app.staticTexts["favorite.milo"]
        let luna = app.staticTexts["favorite.luna"]
        XCTAssertTrue(milo.exists)
        XCTAssertTrue(luna.exists)
        XCTAssertLessThan(milo.frame.midY, luna.frame.midY)
        app.buttons["favorite.remove.milo"].tap()

        app.terminate()
        app.launch()
        app.buttons["nav.favorites"].tap()
        XCTAssertTrue(luna.exists)
        XCTAssertFalse(milo.exists)

        app.terminate()
        app.launchEnvironment["CATINDER_RESET"] = "1"
        app.launch()
        app.buttons["nav.favorites"].tap()
        XCTAssertTrue(app.staticTexts["favorites.empty"].exists)
        XCTAssertFalse(luna.exists)
    }

    func testFavoritesOrderAfterRemovalAndSavingAgain() {
        let app = launch("success")
        let openFavorites = app.buttons["nav.favorites"]
        let openDiscovery = app.buttons["nav.discovery"]
        let save = app.buttons["cat.favorite"]
        let table = app.tables.firstMatch
        let milo = table.staticTexts["favorite.milo"]
        let luna = table.staticTexts["favorite.luna"]

        assertCat("milo", in: app)
        save.tap()
        save.tap()
        app.buttons["cat.next"].tap()
        assertCat("luna", in: app)
        save.tap()
        openFavorites.tap()
        XCTAssertEqual(table.cells.count, 2)
        XCTAssertEqual(app.staticTexts.matching(identifier: "favorite.milo").count, 1)
        XCTAssertEqual(milo.value as? String, "milo")
        XCTAssertEqual(luna.value as? String, "luna")
        XCTAssertLessThan(milo.frame.midY, luna.frame.midY)
        app.buttons["favorite.remove.milo"].tap()
        XCTAssertFalse(milo.exists)

        openDiscovery.tap()
        assertCat("luna", in: app)
        for id in ["leo", "milo"] {
            app.buttons["cat.next"].tap()
            assertCat(id, in: app)
        }
        save.tap()
        openFavorites.tap()
        XCTAssertLessThan(luna.frame.midY, milo.frame.midY)
        app.buttons["favorite.remove.luna"].tap()
        app.buttons["favorite.remove.milo"].tap()
        XCTAssertTrue(app.staticTexts["favorites.empty"].exists)
        XCTAssertEqual(table.cells.count, 0)
    }
}

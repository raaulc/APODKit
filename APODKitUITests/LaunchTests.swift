import XCTest

final class LaunchTests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["--uitesting"]
    }
    
    override func tearDownWithError() throws {
        app = nil
    }
    
    func testAppLaunch() throws {
        app.launch()
        
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 10))
        
        let tabBar = app.tabBars.firstMatch
        XCTAssertTrue(tabBar.exists)
        
        let todayTab = app.tabBars.buttons["Today"]
        XCTAssertTrue(todayTab.exists)
        XCTAssertTrue(todayTab.isSelected)
    }
    
    func testTodayTabContent() throws {
        app.launch()
        
        let todayTab = app.tabBars.buttons["Today"]
        todayTab.tap()
        
        let loadingIndicator = app.progressIndicators.firstMatch
        if loadingIndicator.exists {
            XCTAssertTrue(waitForElementToDisappear(loadingIndicator, timeout: 10))
        }
        
        let todayTitle = app.staticTexts.matching(identifier: "today_title").firstMatch
        if todayTitle.exists {
            XCTAssertTrue(todayTitle.exists)
            XCTAssertFalse(todayTitle.label.isEmpty)
        }
        
        let explanation = app.staticTexts.matching(identifier: "today_explanation").firstMatch
        if explanation.exists {
            XCTAssertTrue(explanation.exists)
            XCTAssertFalse(explanation.label.isEmpty)
        }
    }
    
    private func waitForElementToDisappear(_ element: XCUIElement, timeout: TimeInterval = 5.0) -> Bool {
        let predicate = NSPredicate(format: "exists == false")
        let expectation = XCTNSPredicateExpectation(predicate: predicate, object: element)
        let result = XCTWaiter().wait(for: [expectation], timeout: timeout)
        return result == .completed
    }
}

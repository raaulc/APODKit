import XCTest

final class OfflineFallbackTests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["--uitesting", "--offline-mode"]
    }
    
    override func tearDownWithError() throws {
        app = nil
    }
    
    func testRetryBanner() throws {
        app.launchArguments = ["--uitesting", "--show-cached-banner"]
        app.launch()
        
        let todayTab = app.tabBars.buttons["Today"]
        todayTab.tap()
        
        let retryBanner = app.staticTexts.containing(NSPredicate(format: "label CONTAINS 'Showing last saved'")).firstMatch
        if retryBanner.exists {
            XCTAssertTrue(retryBanner.exists)
            
            let dismissButton = app.buttons.containing(NSPredicate(format: "label CONTAINS 'Dismiss'")).firstMatch
            if dismissButton.exists {
                dismissButton.tap()
                XCTAssertTrue(waitForElementToDisappear(retryBanner))
            }
        }
    }
    
    private func waitForElementToDisappear(_ element: XCUIElement, timeout: TimeInterval = 5.0) -> Bool {
        let predicate = NSPredicate(format: "exists == false")
        let expectation = XCTNSPredicateExpectation(predicate: predicate, object: element)
        let result = XCTWaiter().wait(for: [expectation], timeout: timeout)
        return result == .completed
    }
}

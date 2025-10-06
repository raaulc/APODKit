import XCTest

final class AccessibilityTests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["--uitesting"]
    }
    
    override func tearDownWithError() throws {
        app = nil
    }
    
    func testTabBarAccessibility() throws {
        app.launch()
        
        let todayTab = app.tabBars.buttons["Today"]
        XCTAssertTrue(todayTab.exists)
        XCTAssertTrue(todayTab.isHittable)
        
        let browseTab = app.tabBars.buttons["Browse"]
        XCTAssertTrue(browseTab.exists)
        XCTAssertTrue(browseTab.isHittable)
        
        let settingsTab = app.tabBars.buttons["Settings"]
        XCTAssertTrue(settingsTab.exists)
        XCTAssertTrue(settingsTab.isHittable)
    }
    
    func testTodayTabAccessibility() throws {
        app.launch()
        let todayTab = app.tabBars.buttons["Today"]
        todayTab.tap()
        
        let loadingIndicator = app.progressIndicators.firstMatch
        if loadingIndicator.exists {
            XCTAssertTrue(waitForElementToDisappear(loadingIndicator, timeout: 10))
        }
        
        let todayTitle = app.staticTexts.matching(identifier: "today_title").firstMatch
        if todayTitle.exists {
            XCTAssertTrue(todayTitle.isHittable)
            XCTAssertFalse(todayTitle.label.isEmpty)
        }
        
        let explanation = app.staticTexts.matching(identifier: "today_explanation").firstMatch
        if explanation.exists {
            XCTAssertTrue(explanation.isHittable)
            XCTAssertFalse(explanation.label.isEmpty)
        }
    }
    
    func testBrowseTabAccessibility() throws {
        app.launch()
        let browseTab = app.tabBars.buttons["Browse"]
        browseTab.tap()
        
        let datePicker = app.datePickers.firstMatch
        XCTAssertTrue(waitForElementToAppear(datePicker))
        
        XCTAssertTrue(datePicker.isHittable)
    }
    
    func testSettingsTabAccessibility() throws {
        app.launch()
        let settingsTab = app.tabBars.buttons["Settings"]
        settingsTab.tap()
        
        let apiKeyField = app.textFields.firstMatch
        if apiKeyField.exists {
            XCTAssertTrue(apiKeyField.isHittable)
        }
        
        let clearCacheButton = app.buttons.containing(NSPredicate(format: "label CONTAINS 'Clear Cache'")).firstMatch
        if clearCacheButton.exists {
            XCTAssertTrue(clearCacheButton.isHittable)
        }
    }
    
    private func waitForElementToAppear(_ element: XCUIElement, timeout: TimeInterval = 5.0) -> Bool {
        let predicate = NSPredicate(format: "exists == true")
        let expectation = XCTNSPredicateExpectation(predicate: predicate, object: element)
        let result = XCTWaiter().wait(for: [expectation], timeout: timeout)
        return result == .completed
    }
    
    private func waitForElementToDisappear(_ element: XCUIElement, timeout: TimeInterval = 5.0) -> Bool {
        let predicate = NSPredicate(format: "exists == false")
        let expectation = XCTNSPredicateExpectation(predicate: predicate, object: element)
        let result = XCTWaiter().wait(for: [expectation], timeout: timeout)
        return result == .completed
    }
}

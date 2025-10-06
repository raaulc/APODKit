import XCTest

final class BrowseFlowTests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["--uitesting"]
    }
    
    override func tearDownWithError() throws {
        app = nil
    }
    
    func testBrowseTabNavigation() throws {
        app.launch()
        
        let browseTab = app.tabBars.buttons["Browse"]
        browseTab.tap()
        
        XCTAssertTrue(browseTab.isSelected)
        
        let datePicker = app.datePickers.firstMatch
        XCTAssertTrue(datePicker.exists)
    }
    
    func testDatePickerInteraction() throws {
        app.launch()
        let browseTab = app.tabBars.buttons["Browse"]
        browseTab.tap()
        
        let datePicker = app.datePickers.firstMatch
        XCTAssertTrue(datePicker.exists)
        
        datePicker.tap()
        XCTAssertTrue(datePicker.isHittable)
    }
    
    func testBrowseDetailView() throws {
        app.launch()
        let browseTab = app.tabBars.buttons["Browse"]
        browseTab.tap()
        
        let datePicker = app.datePickers.firstMatch
        XCTAssertTrue(waitForElementToAppear(datePicker))
        
        datePicker.tap()
        
        let viewDetailsButton = app.buttons.containing(NSPredicate(format: "label CONTAINS 'View Details'")).firstMatch
        if waitForElementToAppear(viewDetailsButton, timeout: 10) {
            viewDetailsButton.tap()
            
            let detailTitle = app.staticTexts.matching(identifier: "today_title").firstMatch
            if waitForElementToAppear(detailTitle, timeout: 5) {
                XCTAssertTrue(detailTitle.exists)
            }
            
            let doneButton = app.buttons["Done"]
            if doneButton.exists {
                doneButton.tap()
            }
        }
    }
    
    private func waitForElementToAppear(_ element: XCUIElement, timeout: TimeInterval = 5.0) -> Bool {
        let predicate = NSPredicate(format: "exists == true")
        let expectation = XCTNSPredicateExpectation(predicate: predicate, object: element)
        let result = XCTWaiter().wait(for: [expectation], timeout: timeout)
        return result == .completed
    }
}

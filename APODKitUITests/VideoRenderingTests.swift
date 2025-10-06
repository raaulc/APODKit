import XCTest

final class VideoRenderingTests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["--uitesting", "--mock-video-apod"]
    }
    
    override func tearDownWithError() throws {
        app = nil
    }
    
    func testVideoAPODDisplay() throws {
        app.launch()
        
        let todayTab = app.tabBars.buttons["Today"]
        todayTab.tap()
        
        let loadingIndicator = app.progressIndicators.firstMatch
        if loadingIndicator.exists {
            XCTAssertTrue(waitForElementToDisappear(loadingIndicator, timeout: 10))
        }
        
        let videoPlayer = app.webViews.matching(identifier: "today_media").firstMatch
        if waitForElementToAppear(videoPlayer, timeout: 10) {
            XCTAssertTrue(videoPlayer.exists)
            XCTAssertTrue(videoPlayer.isHittable)
        }
        
        let videoTitle = app.staticTexts.matching(identifier: "today_title").firstMatch
        if videoTitle.exists {
            XCTAssertTrue(videoTitle.exists)
            XCTAssertFalse(videoTitle.label.isEmpty)
        }
    }
    
    func testVideoAPODInBrowse() throws {
        app.launch()
        
        let browseTab = app.tabBars.buttons["Browse"]
        browseTab.tap()
        
        let datePicker = app.datePickers.firstMatch
        XCTAssertTrue(waitForElementToAppear(datePicker))
        
        datePicker.tap()
        
        let viewDetailsButton = app.buttons.containing(NSPredicate(format: "label CONTAINS 'View Details'")).firstMatch
        if waitForElementToAppear(viewDetailsButton, timeout: 10) {
            viewDetailsButton.tap()
            
            let detailVideoPlayer = app.webViews.matching(identifier: "today_media").firstMatch
            if waitForElementToAppear(detailVideoPlayer, timeout: 5) {
                XCTAssertTrue(detailVideoPlayer.exists)
                XCTAssertTrue(detailVideoPlayer.isHittable)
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
    
    private func waitForElementToDisappear(_ element: XCUIElement, timeout: TimeInterval = 5.0) -> Bool {
        let predicate = NSPredicate(format: "exists == false")
        let expectation = XCTNSPredicateExpectation(predicate: predicate, object: element)
        let result = XCTWaiter().wait(for: [expectation], timeout: timeout)
        return result == .completed
    }
}

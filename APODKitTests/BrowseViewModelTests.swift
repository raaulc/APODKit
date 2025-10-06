import XCTest
@testable import APODKit

@MainActor
final class BrowseViewModelTests: XCTestCase {
    var viewModel: BrowseViewModel!
    var mockService: MockAPODService!
    var mockCache: MockAPODCache!
    
    override func setUp() {
        super.setUp()
        
        mockService = MockAPODService()
        mockCache = MockAPODCache()
        
        viewModel = BrowseViewModel(
            service: mockService,
            cache: mockCache,
            apiKey: "test_key",
            allowHDOnCellular: false
        )
    }
    
    override func tearDown() {
        viewModel = nil
        mockService = nil
        mockCache = nil
        super.tearDown()
    }
    
    func testMaxDate() {
        let maxDate = viewModel.maxDate
        let today = Date()
        
        // Compare dates by calendar components (ignore time)
        let calendar = Calendar.current
        XCTAssertEqual(calendar.component(.year, from: maxDate), calendar.component(.year, from: today))
        XCTAssertEqual(calendar.component(.month, from: maxDate), calendar.component(.month, from: today))
        XCTAssertEqual(calendar.component(.day, from: maxDate), calendar.component(.day, from: today))
    }
    
    func testDateChanged_ValidDate() async {
        // Use a date more than 7 days ago to avoid fallback date logic
        let testDate = Calendar.current.date(byAdding: .day, value: -10, to: Date())!
        let expectedAPOD = createSampleAPOD(date: testDate)
        mockService.mockAPOD = expectedAPOD
        mockService.mockImageData = createSampleImageData()
        
        viewModel.selectedDate = testDate
        
        viewModel.dateChanged()
        
        // Wait for the async operation to complete with longer timeout
        try? await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
        
        XCTAssertEqual(viewModel.apod?.title, expectedAPOD.title)
        XCTAssertNotNil(viewModel.imageData)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNil(viewModel.errorMessage)
    }
    
    func testDateChanged_InvalidDate() async {
        let futureDate = Calendar.current.date(byAdding: .day, value: 1, to: Date())!
        viewModel.selectedDate = futureDate
        
        viewModel.dateChanged()
        
        XCTAssertNil(viewModel.apod)
        XCTAssertNil(viewModel.imageData)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertEqual(viewModel.errorMessage, "Cannot select future dates")
    }
    
    
    func testLoadAPOD_NetworkError() async {
        // Use a date more than 7 days ago to avoid fallback date logic
        let testDate = Calendar.current.date(byAdding: .day, value: -20, to: Date())!
        mockService.shouldThrowError = true
        mockService.mockError = AppError.network("Network error")
        
        // Ensure cache also fails to prevent fallback
        mockCache.shouldThrowError = true
        mockCache.mockError = AppError.noCache
        
        viewModel.selectedDate = testDate
        viewModel.dateChanged()
        
        // Wait for the async operation to complete with longer timeout
        try? await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
        
        XCTAssertNil(viewModel.apod)
        XCTAssertNil(viewModel.imageData)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNotNil(viewModel.errorMessage)
    }
    
    
    private func createSampleAPOD(date: Date = Date()) -> APOD {
        return APOD(
            date: date,
            title: "Test APOD",
            explanation: "This is a test APOD.",
            mediaType: .image,
            url: URL(string: "https://example.com/test.jpg")!,
            hdurl: URL(string: "https://example.com/test_hd.jpg"),
            copyright: "Test Copyright"
        )
    }
    
    private func createSampleImageData() -> Data {
        // Create a minimal valid PNG data to avoid UIImage memory issues
        // This is a 1x1 transparent PNG
        let pngData = Data([
            0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D,
            0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
            0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
            0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
            0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
            0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82
        ])
        return pngData
    }
}


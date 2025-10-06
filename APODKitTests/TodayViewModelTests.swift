import XCTest
@testable import APODKit

@MainActor
final class TodayViewModelTests: XCTestCase {
    var viewModel: TodayViewModel!
    var mockService: MockAPODService!
    var mockCache: MockAPODCache!
    
    override func setUp() {
        super.setUp()
        
        mockService = MockAPODService()
        mockCache = MockAPODCache()
        
        viewModel = TodayViewModel(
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
        
    func testOnAppear_NetworkError_ShowsCached() async {
        let cachedAPOD = createSampleAPOD()
        let cachedImageData = createSampleImageData()
        
        mockService.shouldThrowError = true
        mockService.mockError = AppError.network("Network error")
        mockCache.mockAPOD = cachedAPOD
        mockCache.mockImageData = cachedImageData
        
        viewModel.onAppear()
        
        // Wait for the async operation to complete
        try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
        
        XCTAssertEqual(viewModel.apod?.title, cachedAPOD.title)
        XCTAssertNotNil(viewModel.imageData)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertTrue(viewModel.isShowingCached)
    }
    
    func testOnAppear_NetworkError_NoCachedData() async {
        mockService.shouldThrowError = true
        mockService.mockError = AppError.network("Network error")
        mockCache.shouldThrowError = true
        mockCache.mockError = AppError.noCache
        
        viewModel.onAppear()
        
        // Wait for the async operation to complete
        try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
        
        XCTAssertNil(viewModel.apod)
        XCTAssertNil(viewModel.imageData)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNotNil(viewModel.errorMessage)
        XCTAssertFalse(viewModel.isShowingCached)
    }
    
    private func createSampleAPOD() -> APOD {
        return APOD(
            date: Date(),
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


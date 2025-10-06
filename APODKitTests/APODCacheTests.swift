import XCTest
@testable import APODKit

final class APODCacheTests: XCTestCase {
    var cache: APODCache!
    
    override func setUp() {
        super.setUp()
        cache = APODCache()
    }
    
    override func tearDown() {
        try? cache.clear()
        cache = nil
        super.tearDown()
    }
    
    func testSaveAndLoad_WithImage() throws {
        let apod = createSampleAPOD()
        let imageData = createSampleImageData()
        
        try cache.save(apod: apod, imageData: imageData, isToday: false)
        let (loadedAPOD, loadedImageData) = try cache.load(isToday: false)
        
        XCTAssertEqual(loadedAPOD.title, apod.title)
        
        // Compare dates by calendar components (ignore time precision)
        let calendar = Calendar.current
        XCTAssertEqual(calendar.component(.year, from: loadedAPOD.date), calendar.component(.year, from: apod.date))
        XCTAssertEqual(calendar.component(.month, from: loadedAPOD.date), calendar.component(.month, from: apod.date))
        XCTAssertEqual(calendar.component(.day, from: loadedAPOD.date), calendar.component(.day, from: apod.date))
        
        XCTAssertEqual(loadedAPOD.mediaType, apod.mediaType)
        XCTAssertEqual(loadedImageData, imageData)
    }
    
    func testSaveAndLoad_WithoutImage() throws {
        let apod = createSampleAPOD()
        
        try cache.save(apod: apod, imageData: nil, isToday: false)
        let (loadedAPOD, loadedImageData) = try cache.load(isToday: false)
        
        XCTAssertEqual(loadedAPOD.title, apod.title)
        
        // Compare dates by calendar components (ignore time precision)
        let calendar = Calendar.current
        XCTAssertEqual(calendar.component(.year, from: loadedAPOD.date), calendar.component(.year, from: apod.date))
        XCTAssertEqual(calendar.component(.month, from: loadedAPOD.date), calendar.component(.month, from: apod.date))
        XCTAssertEqual(calendar.component(.day, from: loadedAPOD.date), calendar.component(.day, from: apod.date))
        
        XCTAssertEqual(loadedAPOD.mediaType, apod.mediaType)
        XCTAssertNil(loadedImageData)
    }
    
    func testLoad_NoCachedData() {
        do {
            _ = try cache.load(isToday: false)
            XCTFail("Expected no cached data error")
        } catch let error as AppError {
            XCTAssertEqual(error, .noCache)
        } catch {
            XCTFail("Expected AppError.noCache, got \(error)")
        }
    }
    
    func testClear() throws {
        let apod = createSampleAPOD()
        let imageData = createSampleImageData()
        
        try cache.save(apod: apod, imageData: imageData, isToday: false)
        let (_, _) = try cache.load(isToday: false)
        
        try cache.clear()
        
        do {
            _ = try cache.load(isToday: false)
            XCTFail("Expected no cached data error after clear")
        } catch let error as AppError {
            XCTAssertEqual(error, .noCache)
        } catch {
            XCTFail("Expected AppError.noCache, got \(error)")
        }
    }
    
    private func createSampleAPOD() -> APOD {
        return APOD(
            date: Date(),
            title: "Test APOD",
            explanation: "This is a test APOD for unit testing.",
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

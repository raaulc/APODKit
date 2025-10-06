import XCTest
@testable import APODKit

@MainActor
final class APODServiceTests: XCTestCase {
    var service: APODService!
    var mockSession: URLSession!
    
    override func setUp() {
        super.setUp()
        
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [URLProtocolMock.self]
        mockSession = URLSession(configuration: config)
        service = APODService(session: mockSession)
    }
    
    override func tearDown() {
        URLProtocolMock.reset()
        service = nil
        mockSession = nil
        super.tearDown()
    }
    
    func testFetchAPOD_Success_Image() async throws {
        let testDate = Date()
        let apiKey = "test_key"
        let mockData = try loadFixture("apod_image.json")
        let mockURL = try buildAPODURL(for: testDate, apiKey: apiKey)
        
        let mockResponse = HTTPURLResponse(
            url: mockURL,
            statusCode: 200,
            httpVersion: nil,
            headerFields: ["Content-Type": "application/json"]
        )
        
        URLProtocolMock.mockResponse(
            for: mockURL,
            data: mockData,
            response: mockResponse,
            error: nil
        )
        
        let apod = try await service.fetch(date: testDate, apiKey: apiKey)
        
        XCTAssertEqual(apod.title, "Aurora from Space")
        XCTAssertEqual(apod.mediaType, .image)
        XCTAssertEqual(apod.copyright, "NASA")
    }
    
    func testFetchAPOD_Success_Video() async throws {
        let testDate = Date()
        let apiKey = "test_key"
        let mockData = try loadFixture("apod_video.json")
        let mockURL = try buildAPODURL(for: testDate, apiKey: apiKey)
        
        let mockResponse = HTTPURLResponse(
            url: mockURL,
            statusCode: 200,
            httpVersion: nil,
            headerFields: ["Content-Type": "application/json"]
        )
        
        URLProtocolMock.mockResponse(
            for: mockURL,
            data: mockData,
            response: mockResponse,
            error: nil
        )
        
        let apod = try await service.fetch(date: testDate, apiKey: apiKey)
        
        XCTAssertEqual(apod.title, "Sample Video APOD")
        XCTAssertEqual(apod.mediaType, .video)
    }
    
    func testFetchAPOD_HTTPError_429() async {
        let testDate = Date()
        let apiKey = "test_key"
        let mockURL = try! buildAPODURL(for: testDate, apiKey: apiKey)
        
        let mockResponse = HTTPURLResponse(
            url: mockURL,
            statusCode: 429,
            httpVersion: nil,
            headerFields: nil
        )
        
        URLProtocolMock.mockResponse(
            for: mockURL,
            data: nil,
            response: mockResponse,
            error: nil
        )
        
        do {
            _ = try await service.fetch(date: testDate, apiKey: apiKey)
            XCTFail("Expected API limit error")
        } catch let error as AppError {
            XCTAssertEqual(error, .apiLimit)
        } catch {
            XCTFail("Expected AppError.apiLimit, got \(error)")
        }
    }
    
    private func buildAPODURL(for date: Date, apiKey: String) throws -> URL {
        let dateString = APODDateFormatter.apiFormatter.string(from: date)
        let urlString = "https://api.nasa.gov/planetary/apod?api_key=\(apiKey)&date=\(dateString)"
        guard let url = URL(string: urlString) else {
            throw AppError.network("Invalid URL")
        }
        return url
    }
    
    private func loadFixture(_ filename: String) throws -> Data {
        let bundle = Bundle(for: type(of: self))
        guard let url = bundle.url(forResource: filename, withExtension: nil, subdirectory: "Fixtures") else {
            // Try without subdirectory as fallback
            guard let fallbackUrl = bundle.url(forResource: filename, withExtension: nil) else {
                throw AppError.network("Fixture not found: \(filename)")
            }
            return try Data(contentsOf: fallbackUrl)
        }
        return try Data(contentsOf: url)
    }
}

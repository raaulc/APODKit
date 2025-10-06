import Foundation
@testable import APODKit

// MARK: - Mock Service

class MockAPODService: APODServiceProtocol {
    var mockAPOD: APOD?
    var mockImageData: Data?
    var shouldThrowError = false
    var mockError: AppError?
    
    func fetch(date: Date, apiKey: String) async throws -> APOD {
        if shouldThrowError {
            throw mockError ?? AppError.network("Mock error")
        }
        
        guard let mockAPOD = mockAPOD else {
            throw AppError.network("No mock APOD set")
        }
        
        return mockAPOD
    }
    
    func downloadImageData(from url: URL) async throws -> Data {
        if shouldThrowError {
            throw mockError ?? AppError.network("Mock error")
        }
        
        guard let mockImageData = mockImageData else {
            throw AppError.network("No mock image data set")
        }
        
        return mockImageData
    }
}

// MARK: - Mock Cache

final class MockAPODCache: APODCacheProtocol, @unchecked Sendable {
    private let lock = NSLock()
    private var _mockAPOD: APOD?
    private var _mockImageData: Data?
    private var _shouldThrowError = false
    private var _mockError: AppError?
    
    var mockAPOD: APOD? {
        get { 
            lock.lock()
            defer { lock.unlock() }
            return _mockAPOD 
        }
        set { 
            lock.lock()
            defer { lock.unlock() }
            _mockAPOD = newValue 
        }
    }
    
    var mockImageData: Data? {
        get { 
            lock.lock()
            defer { lock.unlock() }
            return _mockImageData 
        }
        set { 
            lock.lock()
            defer { lock.unlock() }
            _mockImageData = newValue 
        }
    }
    
    var shouldThrowError: Bool {
        get { 
            lock.lock()
            defer { lock.unlock() }
            return _shouldThrowError 
        }
        set { 
            lock.lock()
            defer { lock.unlock() }
            _shouldThrowError = newValue 
        }
    }
    
    var mockError: AppError? {
        get { 
            lock.lock()
            defer { lock.unlock() }
            return _mockError 
        }
        set { 
            lock.lock()
            defer { lock.unlock() }
            _mockError = newValue 
        }
    }
    
    init() {
        // No file system operations
    }
    
    func save(apod: APOD, imageData: Data?, isToday: Bool = false) throws {
        if shouldThrowError {
            throw mockError ?? AppError.network("Mock error")
        }
        mockAPOD = apod
        mockImageData = imageData
    }
    
    func load(isToday: Bool = false) throws -> (apod: APOD, imageData: Data?) {
        if shouldThrowError {
            throw mockError ?? AppError.network("Mock error")
        }
        
        guard let mockAPOD = mockAPOD else {
            throw AppError.noCache
        }
        
        return (mockAPOD, mockImageData)
    }
    
    func clear() throws {
        mockAPOD = nil
        mockImageData = nil
    }
}

import Foundation

class APODCache: APODCacheProtocol {
    private let fileManager = FileManager.default
    
    private var documentsDirectory: URL {
        fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
    }
    
    private var todayAPODURL: URL {
        documentsDirectory.appendingPathComponent("today.json")
    }
    
    private var historicalAPODURL: URL {
        documentsDirectory.appendingPathComponent("historical.json")
    }
    
    private var imagesDirectory: URL {
        documentsDirectory.appendingPathComponent("Images")
    }
    
    init() {
        try? fileManager.createDirectory(at: documentsDirectory, withIntermediateDirectories: true)
        try? fileManager.createDirectory(at: imagesDirectory, withIntermediateDirectories: true)
    }
    
    func save(apod: APOD, imageData: Data?, isToday: Bool = false) throws {
        // Save APOD JSON
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .formatted(APODDateFormatter.apiFormatter)
        let jsonData = try encoder.encode(apod)
        
        let targetURL = isToday ? todayAPODURL : historicalAPODURL
        try jsonData.write(to: targetURL)
        
        // Save image if provided
        if let imageData = imageData {
            let imageURL = imageURL(for: apod.url)
            try imageData.write(to: imageURL)
        }
    }
    
    func load(isToday: Bool = false) throws -> (apod: APOD, imageData: Data?) {
        let targetURL = isToday ? todayAPODURL : historicalAPODURL
        
        // TODO: This could be cleaner but it works
        guard fileManager.fileExists(atPath: targetURL.path) else {
            throw AppError.noCache
        }
        
        // Load APOD JSON
        let jsonData = try Data(contentsOf: targetURL)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .formatted(APODDateFormatter.apiFormatter)
        let apod = try decoder.decode(APOD.self, from: jsonData)
        
        // Load image if available
        let imageURL = imageURL(for: apod.url)
        let imageData = fileManager.fileExists(atPath: imageURL.path) ? try Data(contentsOf: imageURL) : nil
        
        return (apod, imageData)
    }
    
    func clear() throws {
        if fileManager.fileExists(atPath: todayAPODURL.path) {
            try fileManager.removeItem(at: todayAPODURL)
        }
        
        if fileManager.fileExists(atPath: historicalAPODURL.path) {
            try fileManager.removeItem(at: historicalAPODURL)
        }
        
        let files = try fileManager.contentsOfDirectory(at: imagesDirectory, includingPropertiesForKeys: nil)
        for file in files {
            try fileManager.removeItem(at: file)
        }
    }
    
    private func imageURL(for url: URL) -> URL {
        let hash = url.absoluteString.hash
        return imagesDirectory.appendingPathComponent("\(hash).img")
    }
}

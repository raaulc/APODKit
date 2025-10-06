import Foundation

protocol APODServiceProtocol {
    func fetch(date: Date, apiKey: String) async throws -> APOD
    func downloadImageData(from url: URL) async throws -> Data
}

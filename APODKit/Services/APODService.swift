import Foundation

class APODService: APODServiceProtocol {
    private let session: URLSession
    
    init(session: URLSession = .shared) {
        self.session = session
    }
    
    func fetch(date: Date, apiKey: String) async throws -> APOD {
        // TODO: Add proper logging here instead of print statements
        let dateString = APODDateFormatter.apiFormatter.string(from: date)
        let urlString = "https://api.nasa.gov/planetary/apod?api_key=\(apiKey)&date=\(dateString)"
        
        guard let url = URL(string: urlString) else {
            throw AppError.network("Invalid URL")
        }
        
        let (data, response) = try await session.data(from: url)
        
        if let httpResponse = response as? HTTPURLResponse {
            if httpResponse.statusCode == 429 {
                throw AppError.apiLimit
            }
            guard 200...299 ~= httpResponse.statusCode else {
                throw AppError.network("HTTP \(httpResponse.statusCode)")
            }
        }
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .formatted(APODDateFormatter.apiFormatter)
        
        let dto = try decoder.decode(APODResponseDTO.self, from: data)
        return try dto.toAPOD()
    }
    
    func downloadImageData(from url: URL) async throws -> Data {
        let (data, response) = try await session.data(from: url)
        
        if let httpResponse = response as? HTTPURLResponse {
            guard 200...299 ~= httpResponse.statusCode else {
                throw AppError.network("HTTP \(httpResponse.statusCode)")
            }
        }
        
        return data
    }
}

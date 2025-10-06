import Foundation

// MARK: - APOD Model

struct APOD: Codable, Equatable {
    let date: Date
    let title: String
    let explanation: String
    let mediaType: MediaType
    let url: URL
    let hdurl: URL?
    let copyright: String?
    
    func displayURL(useHD: Bool) -> URL {
        if useHD, let hdurl = hdurl {
            return hdurl
        }
        return url
    }
}

enum MediaType: String, Codable {
    case image = "image"
    case video = "video"
}

// MARK: - API Response DTO

struct APODResponseDTO: Codable {
    let date: String
    let title: String
    let explanation: String
    let mediaType: String
    let url: String
    let hdurl: String?
    let copyright: String?
    
    enum CodingKeys: String, CodingKey {
        case date, title, explanation, url, hdurl, copyright
        case mediaType = "media_type"
    }
    
    func toAPOD() throws -> APOD {
        guard let date = APODDateFormatter.apiFormatter.date(from: self.date) else {
            throw AppError.invalidDate
        }
        
        guard let mediaType = MediaType(rawValue: self.mediaType) else {
            throw AppError.decoding("Invalid media type: \(self.mediaType)")
        }
        
        guard let url = URL(string: self.url) else {
            throw AppError.decoding("Invalid URL: \(self.url)")
        }
        
        let hdurl = self.hdurl.flatMap(URL.init)
        
        return APOD(
            date: date,
            title: title,
            explanation: explanation,
            mediaType: mediaType,
            url: url,
            hdurl: hdurl,
            copyright: copyright
        )
    }
}

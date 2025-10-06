import Foundation

enum AppError: LocalizedError, Equatable {
    case network(String)
    case decoding(String)
    case apiLimit
    case invalidDate
    case noCache
    
    var errorDescription: String? {
        switch self {
        case .network(let message):
            return "Network error: \(message)"
        case .decoding(let message):
            return "Decoding error: \(message)"
        case .apiLimit:
            return "API rate limit exceeded. Please try again later."
        case .invalidDate:
            return "Invalid date format"
        case .noCache:
            return "No cached data available"
        }
    }
}

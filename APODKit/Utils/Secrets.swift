import Foundation

struct Secrets {
    static let shared = Secrets()
    
    private let plistName = "Secrets"
    
    private init() {}
    
    var nasaAPIKey: String {
        guard let path = Bundle.main.path(forResource: plistName, ofType: "plist"),
              let plist = NSDictionary(contentsOfFile: path),
              let apiKey = plist["MY_API_KEY"] as? String,
              !apiKey.isEmpty && apiKey != "YOUR_API_KEY_HERE" else {
            // Fallback to demo key if secrets are not properly configured
            return "DEMO_KEY"
        }
        return apiKey
    }
}

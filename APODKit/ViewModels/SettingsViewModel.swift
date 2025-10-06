import Foundation
import SwiftUI
import Combine

enum AppTheme: String, CaseIterable {
    case system = "System"
    case light = "Light"
    case dark = "Dark"
    
    var colorScheme: ColorScheme? {
        switch self {
        case .system:
            return nil
        case .light:
            return .light
        case .dark:
            return .dark
        }
    }
}

@MainActor
class SettingsViewModel: ObservableObject {
    @AppStorage("selectedTheme") var selectedTheme: AppTheme = .system
    
    private let cache: APODCacheProtocol
    
    // Notification center to notify other ViewModels when cache is cleared
    private let notificationCenter = NotificationCenter.default
    
    // Cache status properties
    @Published var todayCacheStatus: CacheStatus?
    @Published var historicalCacheStatus: CacheStatus?
    
    init(cache: APODCacheProtocol) {
        self.cache = cache
        loadCacheStatus()
        
        // Listen for cache updates
        NotificationCenter.default.addObserver(
            forName: .cacheUpdated,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.loadCacheStatus()
            }
        }
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    func clearCache() {
        try? cache.clear()
        // Post notification that cache was cleared
        notificationCenter.post(name: .cacheCleared, object: nil)
        // Update cache status
        loadCacheStatus()
    }
    
    func loadCacheStatus() {
        todayCacheStatus = getCacheStatus(isToday: true)
        historicalCacheStatus = getCacheStatus(isToday: false)
    }
    
    private func getCacheStatus(isToday: Bool) -> CacheStatus? {
        do {
            let (apod, imageData) = try cache.load(isToday: isToday)
            let fileManager = FileManager.default
            let documentsDirectory = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
            let cacheURL = isToday ? documentsDirectory.appendingPathComponent("today.json") : documentsDirectory.appendingPathComponent("historical.json")
            
            let attributes = try fileManager.attributesOfItem(atPath: cacheURL.path)
            let modificationDate = attributes[.modificationDate] as? Date ?? Date()
            let fileSize = attributes[.size] as? Int64 ?? 0
            
            return CacheStatus(
                hasData: true,
                date: apod.date,
                title: apod.title,
                lastModified: modificationDate,
                fileSize: fileSize,
                hasImage: imageData != nil
            )
        } catch {
            return CacheStatus(
                hasData: false,
                date: nil,
                title: nil,
                lastModified: nil,
                fileSize: 0,
                hasImage: false
            )
        }
    }
}

struct CacheStatus {
    let hasData: Bool
    let date: Date?
    let title: String?
    let lastModified: Date?
    let fileSize: Int64
    let hasImage: Bool
    
    var formattedFileSize: String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useKB, .useMB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: fileSize)
    }
    
    var formattedLastModified: String {
        guard let lastModified = lastModified else { return "Never" }
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: lastModified)
    }
}

extension Notification.Name {
    static let cacheCleared = Notification.Name("cacheCleared")
    static let cacheUpdated = Notification.Name("cacheUpdated")
}

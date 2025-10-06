import Foundation
import SwiftUI
import Combine

@MainActor
class TodayViewModel: ObservableObject {
    @Published var apod: APOD?
    @Published var imageData: Data?
    @Published var isLoading = false
    @Published var isShowingCached = false
    @Published var errorMessage: String?
    
    // Track when we last attempted to fetch data to prevent constant retries
    private var lastFetchAttempt: Date?
    
    private let service: APODServiceProtocol
    private let cache: APODCacheProtocol
    private let apiKey: String
    let allowHDOnCellular: Bool
    
    init(service: APODServiceProtocol, cache: APODCacheProtocol, apiKey: String, allowHDOnCellular: Bool) {
        self.service = service
        self.cache = cache
        self.apiKey = apiKey
        self.allowHDOnCellular = allowHDOnCellular
        
        
        // Listen for cache cleared notifications
        NotificationCenter.default.addObserver(
            forName: .cacheCleared,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.resetState()
            }
        }
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    func onAppear() {
        let hasData = apod != nil
        let today = Date()
        let apodDate = apod?.date ?? Date.distantPast
        
        // Check if the APOD date is within the last 24 hours
        let timeDifference = abs(today.timeIntervalSince(apodDate))
        let isRecentData = hasData && timeDifference < 24 * 60 * 60 // 24 hours in seconds
        
        // Check if we've recently attempted to fetch (within last 30 minutes)
        let hasRecentFetchAttempt = lastFetchAttempt != nil && 
            abs(today.timeIntervalSince(lastFetchAttempt!)) < 30 * 60 // 30 minutes
        
        
        // Only load if we don't have recent data AND we haven't recently attempted to fetch
        if (!hasData || !isRecentData) && !hasRecentFetchAttempt {
            Task {
                await loadTodayAPOD()
            }
        } else {
        }
    }
    
    func refresh() {
        Task {
            await loadTodayAPOD()
        }
    }
    
    private func resetState() {
        // Don't clear the current data immediately - just mark that cache was cleared
        // The data will be cleared when user tries to refresh
        isShowingCached = false
        errorMessage = nil
    }
    
    private func loadTodayAPOD() async {
        lastFetchAttempt = Date() // Record that we're attempting to fetch
        errorMessage = nil
        isShowingCached = false
        
        // First, try to load from cache if we don't have recent data
        let today = Date()
        let apodDate = apod?.date ?? Date.distantPast
        let timeDifference = abs(today.timeIntervalSince(apodDate))
        let isRecentData = apod != nil && timeDifference < 24 * 60 * 60 // 24 hours
        
        if !isRecentData {
            do {
                let (cachedAPOD, cachedImageData) = try cache.load(isToday: true)
                // Check if cached data is recent (within 24 hours)
                let cachedTimeDifference = abs(today.timeIntervalSince(cachedAPOD.date))
                if cachedTimeDifference < 24 * 60 * 60 {
                    self.apod = cachedAPOD
                    self.imageData = cachedImageData
                    self.isShowingCached = true
                    isLoading = false
                    return
                }
            } catch {
                // No cached data or cache error, continue to fetch
            }
            
            // Clear current data since we need fresh data
            apod = nil
            imageData = nil
        } else {
            // We already have today's data, no need to load
            isLoading = false
            return
        }
        
        // Only set loading to true if we're actually going to fetch from API
        isLoading = true
        
        // Try today first, then fallback to previous days if needed
        // NASA sometimes doesn't have today's APOD ready immediately
        // This was annoying to debug - sometimes it just fails for no reason
        let datesToTry = generateFallbackDates()
        
        for (index, date) in datesToTry.enumerated() {
            do {
                let fetchedAPOD = try await service.fetch(date: date, apiKey: apiKey)
                
                // Download image if it's an image type
                var imageData: Data?
                if fetchedAPOD.mediaType == .image {
                    do {
                        imageData = try await service.downloadImageData(from: fetchedAPOD.displayURL(useHD: allowHDOnCellular))
                    } catch {
                        // Continue without image if download fails
                    }
                }
                
                // Save to today's cache
                try cache.save(apod: fetchedAPOD, imageData: imageData, isToday: true)
                
                // Notify that cache was updated
                NotificationCenter.default.post(name: .cacheUpdated, object: nil)
                
                self.apod = fetchedAPOD
                self.imageData = imageData
                
                // If we got data from a fallback date, show cached banner
                if index > 0 {
                    self.isShowingCached = true
                }
                
                // Mark this as the "current" data to prevent repeated loading
                // This prevents the app from constantly trying to fetch when today's data isn't available
                print("TodayViewModel - Successfully loaded APOD from \(date), marking as current data")
                
                isLoading = false
                return
                
            } catch {
                // If this is the last date to try, handle the error
                if index == datesToTry.count - 1 {
                    // Try to load today's cached data
                    do {
                        let (cachedAPOD, cachedImageData) = try cache.load(isToday: true)
                        self.apod = cachedAPOD
                        self.imageData = cachedImageData
                        self.isShowingCached = true
                    } catch {
                        // Provide more helpful error messages
                        if let appError = error as? AppError {
                            switch appError {
                            case .apiLimit:
                                self.errorMessage = "API rate limit exceeded. Please try again later or get your own API key from api.nasa.gov"
                            case .network(let message):
                                self.errorMessage = "Network error: \(message). Please check your internet connection."
                            default:
                                self.errorMessage = appError.localizedDescription
                            }
                        } else {
                            self.errorMessage = "Unable to load APOD. Please check your internet connection and try again."
                        }
                    }
                }
                // Continue to next date if this one failed
            }
        }
        
        isLoading = false
    }
    
    private func generateFallbackDates() -> [Date] {
        let calendar = Calendar.current
        let today = Date()
        
        // Try today, then go back up to 7 days
        // Found that 7 days is usually enough to find a valid APOD
        var dates: [Date] = []
        for i in 0..<7 {
            if let date = calendar.date(byAdding: .day, value: -i, to: today) {
                dates.append(date)
            }
        }
        
        return dates
    }
}

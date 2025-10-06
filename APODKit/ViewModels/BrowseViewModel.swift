import Foundation
import SwiftUI
import Combine

@MainActor
class BrowseViewModel: ObservableObject {
    @Published var selectedDate = Date()
    @Published var apod: APOD?
    @Published var imageData: Data?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isShowingCached = false
    
    private let service: APODServiceProtocol
    private let cache: APODCacheProtocol
    private let apiKey: String
    let allowHDOnCellular: Bool
    
    var maxDate: Date { Date() }
    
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
    
    func dateChanged() {
        guard selectedDate <= maxDate else {
            errorMessage = "Cannot select future dates"
            return
        }
        
        // Check if date is before APOD started (June 16, 1995)
        // Had to look this up - APOD started on this specific date
        // Hardcoded this because I got tired of looking it up every time
        let apodStartDate = Calendar.current.date(from: DateComponents(year: 1995, month: 6, day: 16))!
        guard selectedDate >= apodStartDate else {
            errorMessage = "APOD data is only available from June 16, 1995"
            return
        }
        
        Task {
            await loadAPOD()
        }
    }
    
    private func resetState() {
        // Don't clear the current data immediately - just mark that cache was cleared
        // The data will be cleared when user tries to refresh
        isShowingCached = false
        errorMessage = nil
    }
    
    private func loadAPOD() async {
        isLoading = true
        errorMessage = nil
        apod = nil
        imageData = nil
        isShowingCached = false
        
        // For recent dates (last 7 days), try fallback dates
        // Sometimes recent dates fail, so we try a few days back
        // This logic is a bit messy but it works
        let datesToTry = isRecentDate(selectedDate) ? generateFallbackDates(from: selectedDate) : [selectedDate]
        
        for date in datesToTry {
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
                
                self.apod = fetchedAPOD
                self.imageData = imageData
                
                // Save to cache for future offline access
                try? cache.save(apod: fetchedAPOD, imageData: imageData, isToday: false)
                
                // Notify that cache was updated
                NotificationCenter.default.post(name: .cacheUpdated, object: nil)
                
                isLoading = false
                return
                
            } catch {
                // Continue to next date if this one failed
                continue
            }
        }
        
        // If all dates failed, try to load from cache as fallback
        do {
            let (cachedAPOD, cachedImageData) = try cache.load(isToday: false)
            self.apod = cachedAPOD
            self.imageData = cachedImageData
            self.isShowingCached = true
            self.errorMessage = nil
        } catch {
            self.errorMessage = "Unable to load APOD for this date. The data might not be available yet."
        }
        isLoading = false
    }
    
    private func isRecentDate(_ date: Date) -> Bool {
        let calendar = Calendar.current
        let daysDifference = calendar.dateComponents([.day], from: date, to: Date()).day ?? 0
        return daysDifference <= 7
    }
    
    private func generateFallbackDates(from startDate: Date) -> [Date] {
        let calendar = Calendar.current
        var dates: [Date] = [startDate]
        
        // Add previous 3 days as fallback
        for i in 1...3 {
            if let date = calendar.date(byAdding: .day, value: -i, to: startDate) {
                dates.append(date)
            }
        }
        
        return dates
    }
}

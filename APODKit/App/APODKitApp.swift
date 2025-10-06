import SwiftUI

@main
struct APODKitApp: App {
    @StateObject private var settingsViewModel = SettingsViewModel(cache: APODCache())
    
    var body: some Scene {
        WindowGroup {
            TabView {
                TodayView(
                    service: APODService(),
                    cache: APODCache(),
                    apiKey: AppConfig.nasaAPIKey,
                    allowHDOnCellular: AppConfig.allowHDOnCellular
                )
                .tabItem {
                    Image(systemName: "sun.max")
                    Text("Today")
                }
                
                BrowseView(
                    service: APODService(),
                    cache: APODCache(),
                    apiKey: AppConfig.nasaAPIKey,
                    allowHDOnCellular: AppConfig.allowHDOnCellular
                )
                .tabItem {
                    Image(systemName: "calendar")
                    Text("Browse")
                }
                
                SettingsView(viewModel: settingsViewModel)
                    .tabItem {
                        Image(systemName: "gear")
                        Text("Settings")
                    }
            }
            .preferredColorScheme(settingsViewModel.selectedTheme.colorScheme)
        }
    }
}

import SwiftUI

struct SettingsView: View {
    @ObservedObject var viewModel: SettingsViewModel
    @State private var showingClearCacheAlert = false
    
    var body: some View {
        NavigationView {
            Form {
                Section {
                    Picker("Theme", selection: $viewModel.selectedTheme) {
                        ForEach(AppTheme.allCases, id: \.self) { theme in
                            Text(theme.rawValue).tag(theme)
                        }
                    }
                    .pickerStyle(.segmented)
                } header: {
                    Text("Appearance")
                } footer: {
                    Text("Choose your preferred theme. System follows your device settings.")
                }
                
                Section {
                    CacheStatusRow(
                        title: "Today's Cache",
                        status: viewModel.todayCacheStatus
                    )
                    
                    CacheStatusRow(
                        title: "Historical Cache", 
                        status: viewModel.historicalCacheStatus
                    )
                } header: {
                    Text("Cache Status")
                } footer: {
                    Text("Information about cached APOD data")
                }
                
                Section {
                    Button("Clear Cache") {
                        showingClearCacheAlert = true
                    }
                    .foregroundColor(.red)
                } header: {
                    Text("Storage")
                } footer: {
                    Text("Clear all cached APOD data and images")
                }
                
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
        }
        .alert("Clear Cache", isPresented: $showingClearCacheAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Clear", role: .destructive) {
                viewModel.clearCache()
            }
        } message: {
            Text("This will permanently delete all cached APOD data and images. This action cannot be undone.")
        }
        .onAppear {
            viewModel.loadCacheStatus()
        }
    }
}

struct CacheStatusRow: View {
    let title: String
    let status: CacheStatus?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title)
                    .font(.headline)
                Spacer()
                if let status = status, status.hasData {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                } else {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.red)
                }
            }
            
            if let status = status {
                if status.hasData {
                    VStack(alignment: .leading, spacing: 2) {
                        if let date = status.date {
                            Text("Date: \(APODDateFormatter.displayFormatter.string(from: date))")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        if let title = status.title {
                            Text("Title: \(title)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .lineLimit(1)
                        }
                        
                        Text("Last Modified: \(status.formattedLastModified)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text("Size: \(status.formattedFileSize)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        HStack {
                            Text("Image: \(status.hasImage ? "Yes" : "No")")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Spacer()
                        }
                    }
                } else {
                    Text("No cached data")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.vertical, 2)
    }
}

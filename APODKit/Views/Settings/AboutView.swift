import SwiftUI

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(spacing: 16) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 60))
                            .foregroundColor(.accentColor)
                        
                        Text("APODKit")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text("Astronomy Picture of the Day")
                            .font(.title2)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top)
                    
                    VStack(alignment: .leading, spacing: 16) {
                        Text("About")
                            .font(.headline)
                        
                        Text("APODKit brings you the daily Astronomy Picture of the Day from NASA. Discover the cosmos with stunning images and videos.")
                            .font(.body)
                    }
                    
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Features")
                            .font(.headline)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            FeatureRow(icon: "calendar", text: "Today's APOD with automatic updates")
                            FeatureRow(icon: "calendar.badge.clock", text: "Browse APODs from any date")
                            FeatureRow(icon: "wifi.slash", text: "Offline caching for viewing without internet")
                            FeatureRow(icon: "eye", text: "Full accessibility support")
                            FeatureRow(icon: "video", text: "Video APOD support")
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Credits")
                            .font(.headline)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("• Data provided by NASA's Astronomy Picture of the Day API")
                            Text("• Built with SwiftUI for iOS 18")
                            Text("• Open source and MIT licensed")
                        }
                        .font(.body)
                        .foregroundColor(.secondary)
                    }
                    
                    VStack(spacing: 12) {
                        Link("NASA APOD Website", destination: URL(string: "https://apod.nasa.gov/apod/astropix.html")!)
                            .buttonStyle(.bordered)
                        
                        Link("NASA API Documentation", destination: URL(string: "https://api.nasa.gov/")!)
                            .buttonStyle(.bordered)
                        
                        Link("Get API Key", destination: URL(string: "https://api.nasa.gov/#signUp")!)
                            .buttonStyle(.bordered)
                    }
                    
                    Text("Version 1.0.0")
                        .font(.body)
                        .foregroundColor(.secondary)
                    
                    Spacer(minLength: 20)
                }
                .padding()
            }
            .navigationTitle("About")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.accentColor)
                .frame(width: 20)
            
            Text(text)
                .font(.body)
        }
    }
}

import SwiftUI

struct APODDetailView: View {
    let apod: APOD
    let imageData: Data?
    let service: APODServiceProtocol
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text(APODDateFormatter.displayFormatter.string(from: apod.date))
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Text(apod.title)
                        .font(.title)
                        .fontWeight(.bold)
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityIdentifier("today_title")
                    
                    if apod.mediaType == .video {
                        WebView(url: apod.url)
                            .aspectRatio(16/9, contentMode: .fit)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .accessibilityIdentifier("today_media")
                    } else {
                        AsyncImageView(
                            url: apod.displayURL(useHD: true),
                            imageData: imageData,
                            service: service
                        )
                        .accessibilityIdentifier("today_media")
                    }
                    
                    if let copyright = apod.copyright {
                        Text("Copyright: \(copyright)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .italic()
                    }
                    
                    Text(apod.explanation)
                        .font(.body)
                        .lineLimit(nil)
                        .accessibilityIdentifier("today_explanation")
                    
                    ShareLink(
                        item: apod.url,
                        subject: Text(apod.title),
                        message: Text("Check out this Astronomy Picture of the Day: \(apod.title)")
                    ) {
                        Label("Share", systemImage: "square.and.arrow.up")
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding()
            }
            .navigationTitle("APOD Details")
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

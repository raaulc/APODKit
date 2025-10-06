import SwiftUI

struct AsyncImageView: View {
    let url: URL
    let imageData: Data?
    let service: APODServiceProtocol
    
    @State private var image: UIImage?
    @State private var isLoading = true
    
    var body: some View {
        Group {
            if let image = image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            } else if isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                Image(systemName: "photo")
                    .font(.system(size: 50))
                    .foregroundColor(.secondary)
            }
        }
        .task {
            await loadImage()
        }
    }
    
    private func loadImage() async {
        // Check if we already have image data
        if let imageData = imageData {
            image = UIImage(data: imageData)
            isLoading = false
            return
        }
        
        // Download image
        do {
            let data = try await service.downloadImageData(from: url)
            image = UIImage(data: data)
        } catch {
            // Handle error silently
        }
        
        isLoading = false
    }
}

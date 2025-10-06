import SwiftUI

struct TodayView: View {
    @StateObject private var viewModel: TodayViewModel
    @State private var showBanner = false
    
    init(service: APODServiceProtocol, cache: APODCache, apiKey: String, allowHDOnCellular: Bool) {
        _viewModel = StateObject(wrappedValue: TodayViewModel(
            service: service,
            cache: cache,
            apiKey: apiKey,
            allowHDOnCellular: allowHDOnCellular
        ))
    }
    
    var body: some View {
        NavigationView {
            ZStack(alignment: .top) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if let apod = viewModel.apod {
                        // Date
                        Text(APODDateFormatter.displayFormatter.string(from: apod.date))
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .accessibilityLabel("Date: \(APODDateFormatter.displayFormatter.string(from: apod.date))")
                        
                        // Media (Picture first)
                        Group {
                            if apod.mediaType == .video {
                                WebView(url: apod.displayURL(useHD: viewModel.allowHDOnCellular))
                                    .frame(height: 250)
                                    .accessibilityIdentifier("today_media")
                            } else {
                                AsyncImageView(
                                    url: apod.displayURL(useHD: viewModel.allowHDOnCellular),
                                    imageData: viewModel.imageData,
                                    service: APODService()
                                )
                                .accessibilityIdentifier("today_media")
                            }
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        
                        // Copyright/Author (second)
                        if let copyright = apod.copyright {
                            Text("© \(copyright)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .italic()
                        }
                        
                        // Title
                        Text(apod.title)
                            .font(.title2)
                            .fontWeight(.bold)
                            .accessibilityAddTraits(.isHeader)
                            .accessibilityIdentifier("today_title")
                        
                        // Explanation (Details)
                        Text(apod.explanation)
                            .font(.body)
                            .lineSpacing(4)
                            .accessibilityIdentifier("today_explanation")
                    } else if viewModel.isLoading {
                        ProgressView("Loading...")
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else if let errorMessage = viewModel.errorMessage {
                        VStack {
                            Image(systemName: "exclamationmark.triangle")
                                .font(.system(size: 50))
                                .foregroundColor(.orange)
                            
                            Text("Error")
                                .font(.title2)
                                .fontWeight(.semibold)
                            
                            Text(errorMessage)
                                .font(.body)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                            
                            Button("Try Again") {
                                viewModel.refresh()
                            }
                            .buttonStyle(.borderedProminent)
                        }
                        .padding()
                    }
                }
                .padding()
            }
            .refreshable {
                viewModel.refresh()
            }
            
            if viewModel.isShowingCached && showBanner {
                RetryBannerView(
                    message: "Showing APOD from \(APODDateFormatter.displayFormatter.string(from: viewModel.apod?.date ?? Date())) (today's APOD not available yet)"
                ) {
                    showBanner = false
                }
            }
        }
            .navigationTitle("Today")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        viewModel.refresh()
                    }) {
                        Image(systemName: "arrow.clockwise")
                    }
                    .disabled(viewModel.isLoading)
                }
            }
        .onAppear {
            viewModel.onAppear()
            if viewModel.isShowingCached {
                showBanner = true
            }
        }
        .onChange(of: viewModel.isShowingCached) { _, isShowing in
            if isShowing {
                showBanner = true
            }
        }
        }
    }
}

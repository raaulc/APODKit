import SwiftUI

struct BrowseView: View {
    @StateObject private var viewModel: BrowseViewModel
    @State private var showBanner = false
    
    init(service: APODServiceProtocol, cache: APODCache, apiKey: String, allowHDOnCellular: Bool) {
        _viewModel = StateObject(wrappedValue: BrowseViewModel(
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
                VStack(spacing: 20) {
                    VStack(alignment: .leading) {
                        Text("Select Date")
                            .font(.headline)
                        
                        DatePicker(
                            "APOD Date",
                            selection: $viewModel.selectedDate,
                            in: Calendar.current.date(from: DateComponents(year: 1995, month: 6, day: 16))!...viewModel.maxDate,
                            displayedComponents: .date
                        )
                        .datePickerStyle(.compact)
                        .onChange(of: viewModel.selectedDate) { _, _ in
                            viewModel.dateChanged()
                        }
                    }
                    
                    if viewModel.isLoading {
                        ProgressView("Loading...")
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else if let apod = viewModel.apod {
                        VStack(alignment: .leading, spacing: 16) {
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
                                        .accessibilityIdentifier("browse_media")
                                } else {
                                    AsyncImageView(
                                        url: apod.displayURL(useHD: viewModel.allowHDOnCellular),
                                        imageData: viewModel.imageData,
                                        service: APODService()
                                    )
                                    .accessibilityIdentifier("browse_media")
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
                                .accessibilityIdentifier("browse_title")
                            
                            // Explanation (Details)
                            Text(apod.explanation)
                                .font(.body)
                                .lineSpacing(4)
                                .accessibilityIdentifier("browse_explanation")
                        }
                        .padding()
                    } else if let errorMessage = viewModel.errorMessage {
                        VStack {
                            Image(systemName: "exclamationmark.triangle")
                                .font(.system(size: 40))
                                .foregroundColor(.orange)
                            
                            Text("Error")
                                .font(.title2)
                                .fontWeight(.semibold)
                            
                            Text(errorMessage)
                                .font(.body)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        .padding()
                    }
                }
                .padding()
                }
                
                if viewModel.isShowingCached && showBanner {
                    RetryBannerView(
                        message: "Showing cached APOD from \(APODDateFormatter.displayFormatter.string(from: viewModel.apod?.date ?? Date()))"
                    ) {
                        showBanner = false
                    }
                }
            }
            .navigationTitle("Browse")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        viewModel.dateChanged()
                    }) {
                        Image(systemName: "arrow.clockwise")
                    }
                    .disabled(viewModel.isLoading)
                }
            }
        }
        .onAppear {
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


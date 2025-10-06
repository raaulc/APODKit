# APODKit

iOS app for NASA's Astronomy Picture of the Day. Built with SwiftUI, has caching and works offline.

# Demo 

You can see the demo here - https://youtu.be/aMfuWU4YiRg

## What this app does

 requirements :- 

**Main stuff:**
- Show today's APOD when you open the app (date, title, image/video, explanation)
- Let users pick any date to see that day's APOD
- Cache everything so it works without internet
- Use tab bar (they wanted this for future features)

**Bonus features:**
- Works on iPhone and iPad
- Dark mode
- Accessibility support

**Tech requirements:**
- iOS 18.0 minimum
- No third-party libraries

## How it's built

Used MVVM pattern because it's clean and testable. The main parts:

- **Models**: `APOD` struct, handles the data from NASA's API
- **ViewModels**: `TodayViewModel`, `BrowseViewModel`, `SettingsViewModel` - the business logic
- **Views**: SwiftUI views for each tab
- **Services**: `APODService` does the API calls and downloads images
- **Cache**: `APODCache` saves stuff to disk so it works offline

**Some things I added:**
- Separate caches for today vs historical dates (was having issues with this)
- Fallback dates - sometimes NASA doesn't have today's APOD ready, so it tries the last few days
- Error handling (could be better but works for now)
- Accessibility stuff for VoiceOver
- Theme switching (system/light/dark)

## Tests

Wrote tests for the important stuff:

**Unit tests:**
- `TodayViewModelTests` - tests loading today's APOD, caching, errors
- `BrowseViewModelTests` - date picker, historical APODs, validation
- `APODServiceTests` - API calls and image downloads
- `APODCacheTests` - save/load cache functionality

**UI tests:**
- `LaunchTests` - basic app launch
- `AccessibilityTests` - VoiceOver stuff
- `OfflineFallbackTests` - offline mode 
- `BrowseFlowTests` - date picker flow
- `VideoRenderingTests` - video APODs


## API Key Setup

The app uses `Secrets.plist` for the NASA API key:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>MY_API_KEY</key>
    <string>YOUR_API_KEY_HERE</string>
</dict>
</plist>
```

**Note**: In a real project you'd add `Secrets.plist` to `.gitignore`. I left it in the repo for easy testing - just replace the key with your own from https://api.nasa.gov/

## How to run it

**What you need:**
- Xcode 15+ (probably works with older versions too)
- iOS 18.0+ simulator or device
- NASA API key from https://api.nasa.gov/

**Steps:**

1. Clone the repo and open `APODKit.xcodeproj` in Xcode

2. Get your API key and put it in `APODKit/Resources/Secrets.plist` (replace `YOUR_API_KEY_HERE`) - This is covered in this project though 

3. Pick a simulator or device and hit Run (Cmd+R)

That's it! The app should load today's APOD automatically.


## What the app does

- **Today tab**: Shows today's APOD, auto-updates
- **Browse tab**: Pick any date to see that day's APOD  
- **Settings tab**: Change theme, clear cache, etc.
- **Offline**: Works without internet (shows cached data)
- **Accessibility**: Accessibility support
- **Videos or Images**: Some APODs are videos and some are images, app handles both

The app works pretty well, has good error handling and should work on all iOS devices. Let me know if you find any bugs!

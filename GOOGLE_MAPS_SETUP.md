# Google Maps API Setup Guide

## Why the map is not visible?
The map is not showing because Google Maps requires an API key to function. You need to get a free API key from Google Cloud Platform.

## Steps to get Google Maps API Key:

### 1. Go to Google Cloud Console
- Visit: https://console.cloud.google.com/

### 2. Create a new project (or select existing)
- Click "Select a project" → "New Project"
- Give it a name like "Run Activity App"
- Click "Create"

### 3. Enable Maps SDK for Android
- Go to "APIs & Services" → "Library"
- Search for "Maps SDK for Android"
- Click on it and press "Enable"

### 4. Enable Maps SDK for iOS
- Search for "Maps SDK for iOS"
- Click on it and press "Enable"

### 5. Create API Key
- Go to "APIs & Services" → "Credentials"
- Click "Create Credentials" → "API Key"
- Copy the generated API key

### 6. Restrict the API Key (Recommended for security)
- Click on your API key to edit it
- Under "Application restrictions":
  - For Android: Select "Android apps" and add your package name: `com.example.run_activity`
  - For iOS: Select "iOS apps" and add your bundle ID: `com.example.runActivity`
- Under "API restrictions": Select "Restrict key" and choose:
  - Maps SDK for Android
  - Maps SDK for iOS
  - Geocoding API (optional, for address lookup)

### 7. Update the app with your API key

Replace `YOUR_GOOGLE_MAPS_API_KEY` in these files with your actual API key:

#### Android (android/app/src/main/AndroidManifest.xml):
```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_ACTUAL_API_KEY_HERE" />
```

#### iOS (ios/Runner/AppDelegate.swift):
```swift
GMSServices.provideAPIKey("YOUR_ACTUAL_API_KEY_HERE")
```

### 8. Test the app
After updating the API key, run:
```bash
flutter clean
flutter pub get
flutter run
```

## Important Notes:
- Google Maps API has a free tier with generous limits
- The API key is tied to your Google account
- Keep your API key secure and don't share it publicly
- You can monitor usage in the Google Cloud Console

## Troubleshooting:
- If map still doesn't show, check the console logs for error messages
- Make sure you've enabled the correct APIs for both Android and iOS
- Verify the package name/bundle ID matches your app configuration

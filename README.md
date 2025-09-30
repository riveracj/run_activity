# Run Activity - GPS Fitness Tracking App

A comprehensive Flutter application for tracking running, cycling, walking, and hiking activities with real-time GPS mapping and detailed statistics.

## 🏃‍♂️ Features

### Core Functionality
- **Real-time GPS Tracking**: Track activities with live location updates
- **Interactive Maps**: Google Maps integration with route visualization
- **Activity Types**: Support for Run, Bike, Walk, and Hike activities
- **Manual Logging**: Add activities manually with detailed information
- **Statistics Dashboard**: Comprehensive analytics and progress tracking
- **Activity History**: View and manage all your past activities

### GPS & Mapping Features
- **Live Location Tracking**: Real-time GPS position updates
- **Route Recording**: Complete path tracking with polyline visualization
- **Start/End Markers**: Visual markers for activity start and current position
- **Distance Calculation**: Automatic distance calculation from GPS data
- **Map Controls**: Zoom, pan, and follow-me functionality

### User Interface
- **Modern Material Design**: Clean, intuitive interface
- **Floating Action Buttons**: Quick access to main features
- **Bottom Navigation**: Easy switching between Home and Statistics
- **Responsive Design**: Optimized for mobile devices
- **Dark/Light Theme**: Consistent theming throughout the app

## 📱 Screenshots

### Home Screen
- Activity statistics overview
- Recent activities list
- Quick action buttons for tracking and adding activities

### Tracking Screen
- Real-time map with GPS tracking
- Live statistics (time, distance, pace)
- Start/Pause/Stop controls
- Route visualization

### Statistics Screen
- Comprehensive activity analytics
- Progress charts and graphs
- Activity type breakdowns
- Personal records and achievements

## 🛠️ Technical Features

### Dependencies
- **Flutter SDK**: Cross-platform mobile development
- **Google Maps Flutter**: Interactive mapping and GPS tracking
- **Geolocator**: Location services and GPS functionality
- **Permission Handler**: Location permission management
- **Shared Preferences**: Local data storage
- **Intl**: Date and time formatting

### Architecture
- **MVVM Pattern**: Clean separation of concerns
- **Service Layer**: Centralized data management
- **Model Classes**: Structured data representation
- **State Management**: Flutter's built-in state management

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (>=3.0.0)
- Android Studio / Xcode
- Google Maps API Key

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd run_activity
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Google Maps API**
   - Get API key from [Google Cloud Console](https://console.cloud.google.com/)
   - Enable Maps SDK for Android and iOS
   - Add API key to:
     - `android/app/src/main/AndroidManifest.xml`
     - `ios/Runner/AppDelegate.swift`

4. **Run the app**
   ```bash
   flutter run
   ```

## 📋 Setup Instructions

### Google Maps Configuration

1. **Get API Key**:
   - Visit [Google Cloud Console](https://console.cloud.google.com/)
   - Create new project or select existing
   - Enable Maps SDK for Android and iOS
   - Create API key

2. **Configure Android**:
   ```xml
   <meta-data
       android:name="com.google.android.geo.API_KEY"
       android:value="YOUR_API_KEY_HERE" />
   ```

3. **Configure iOS**:
   ```swift
   GMSServices.provideAPIKey("YOUR_API_KEY_HERE")
   ```

4. **Add SHA-1 Fingerprint** (for Android):
   ```bash
   keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey
   ```

### Permissions

The app requires the following permissions:
- **Location Access**: For GPS tracking
- **Background Location**: For continuous tracking
- **Internet**: For Google Maps and data sync

## 🎯 Usage

### Starting a GPS Activity
1. Tap the green "Start Tracking" button
2. Select activity type (Run, Bike, Walk, Hike)
3. Grant location permissions
4. Begin your activity - the app will track automatically
5. Use pause/resume as needed
6. Stop and save when finished

### Adding Manual Activity
1. Tap the blue "Add Activity" button
2. Fill in activity details:
   - Title (required, 3-50 characters)
   - Date (cannot be future date)
   - Distance in kilometers (0.1-1000 km)
   - Duration in minutes (1-1440 minutes)
   - Activity type
   - Description (optional, max 500 characters)
3. Save the activity

### Viewing Statistics
- Navigate to Statistics tab
- View comprehensive analytics
- Track progress over time
- Analyze activity patterns

## 🔧 Development

### Project Structure
```
lib/
├── main.dart                 # App entry point
├── models/
│   └── activity.dart         # Activity data model
├── pages/
│   ├── home_page.dart        # Main dashboard
│   ├── tracking_page.dart    # GPS tracking interface
│   ├── add_activity_page.dart # Manual activity entry
│   ├── activity_list_page.dart # Activity history
│   └── statistics_page.dart  # Analytics dashboard
└── services/
    ├── activity_service.dart # Data management
    └── location_service.dart # GPS tracking
```

### Key Features Implementation

#### GPS Tracking
- Real-time location updates every 5 meters
- Route polyline visualization
- Distance calculation from GPS coordinates
- Background location services

#### Data Validation
- Comprehensive input validation
- Range checks for all numeric fields
- Character limits for text fields
- Date validation (no future dates)

#### Navigation
- Bottom navigation for main sections
- Floating action buttons for primary actions
- Clean app bar design
- Intuitive user flow

## 📊 Data Storage

- **Local Storage**: Activities stored using SharedPreferences
- **JSON Serialization**: Efficient data persistence
- **Offline Support**: Works without internet connection
- **Data Export**: Easy data backup and restore

## 🔒 Privacy & Security

- **Local Data**: All data stored locally on device
- **No Cloud Sync**: Privacy-focused approach
- **Permission Management**: Granular location permissions
- **API Key Security**: Restricted Google Maps API key

## 🐛 Troubleshooting

### Common Issues

1. **Map not showing**:
   - Verify Google Maps API key is correct
   - Check API key restrictions
   - Ensure Maps SDK is enabled

2. **Location not working**:
   - Grant location permissions
   - Enable location services
   - Check device GPS settings

3. **Build errors**:
   - Run `flutter clean`
   - Run `flutter pub get`
   - Check Flutter version compatibility

## 📈 Future Enhancements

- [ ] Cloud synchronization
- [ ] Social features and sharing
- [ ] Advanced analytics and insights
- [ ] Workout plans and training programs
- [ ] Integration with fitness devices
- [ ] Offline maps support
- [ ] Voice coaching and guidance

## 🤝 Contributing

1. Fork the repository
2. Create feature branch
3. Commit changes
4. Push to branch
5. Create Pull Request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Google Maps for mapping services
- Material Design for UI components
- Open source community for inspiration

---

**Made with ❤️ using Flutter**
# Setup Guide for New Computer

This guide will help you set up and run the Run Activity app on a new computer after cloning the repository.

## ⚠️ Common Error: Gradle Native Services

If you see this error:
```
Could not initialize native services.
Caused by: java.lang.UnsatisfiedLinkError: gradle-fileevents.dll: The specified procedure could not be found
```

Follow these steps to fix it:

---

## 🔧 Step-by-Step Setup

### 1. **Prerequisites** ✅

Ensure you have installed:
- **Flutter SDK** (3.0+) - [Install Flutter](https://docs.flutter.dev/get-started/install)
- **Android Studio** - [Download](https://developer.android.com/studio)
- **JDK 17 or higher** - Comes with Android Studio or [download separately](https://adoptium.net/)
- **Git** - [Download](https://git-scm.com/downloads)

### 2. **Clone the Repository** 📥

```powershell
git clone <your-repository-url>
cd run_activity
```

### 3. **Clean Gradle Cache** 🧹

**IMPORTANT:** On a new computer, always clean Gradle cache first!

```powershell
# Delete Gradle cache (fixes DLL errors)
Remove-Item -Recurse -Force "$env:USERPROFILE\.gradle\caches" -ErrorAction SilentlyContinue
Remove-Item -Recurse -Force "$env:USERPROFILE\.gradle\daemon" -ErrorAction SilentlyContinue
Remove-Item -Recurse -Force "$env:USERPROFILE\.gradle\native" -ErrorAction SilentlyContinue

# Clean Flutter project
flutter clean

# Remove Android build folders
Remove-Item -Recurse -Force android\.gradle -ErrorAction SilentlyContinue
Remove-Item -Recurse -Force android\build -ErrorAction SilentlyContinue
```

### 4. **Verify Java Installation** ☕

```powershell
# Check Java version (should be 17+)
java -version

# Check JAVA_HOME
echo $env:JAVA_HOME
```

**If JAVA_HOME is not set:**
```powershell
# Find Java location (usually in Android Studio)
# Example: C:\Program Files\Android\Android Studio\jbr

# Set JAVA_HOME permanently
[System.Environment]::SetEnvironmentVariable('JAVA_HOME', 'C:\Program Files\Android\Android Studio\jbr', 'User')

# Restart PowerShell after setting JAVA_HOME
```

### 5. **Update Gradle Wrapper** 📦

```powershell
cd android
./gradlew wrapper --gradle-version=8.3 --distribution-type=all
cd ..
```

### 6. **Get Flutter Dependencies** 📥

```powershell
flutter pub get
```

### 7. **Configure Google Maps API Key** 🗺️

**Important:** Replace the API key with your own!

1. Get your Google Maps API key from [Google Cloud Console](https://console.cloud.google.com/)
2. Edit `android/app/src/main/AndroidManifest.xml`:
   ```xml
   <meta-data
       android:name="com.google.android.geo.API_KEY"
       android:value="YOUR_API_KEY_HERE" />
   ```
3. Edit `ios/Runner/AppDelegate.swift` if building for iOS

See [GOOGLE_MAPS_SETUP.md](GOOGLE_MAPS_SETUP.md) for detailed instructions.

### 8. **Run Flutter Doctor** 🩺

```powershell
flutter doctor -v
```

Fix any issues reported (especially Android toolchain).

### 9. **Run the App** 🚀

```powershell
# List available devices
flutter devices

# Run on connected device/emulator
flutter run
```

---

## 🐛 Troubleshooting

### Error: "Could not initialize native services"

**Solution 1: Clean Everything**
```powershell
flutter clean
Remove-Item -Recurse -Force "$env:USERPROFILE\.gradle"
flutter pub get
flutter run
```

**Solution 2: Stop Gradle Daemon**
```powershell
cd android
./gradlew --stop
cd ..
flutter clean
flutter run
```

**Solution 3: Update Gradle**
```powershell
cd android
./gradlew wrapper --gradle-version=8.3
cd ..
flutter run
```

### Error: "SDK location not found"

Create `android/local.properties`:
```properties
sdk.dir=C:\\Users\\YOUR_USERNAME\\AppData\\Local\\Android\\sdk
```

Replace `YOUR_USERNAME` with your actual Windows username.

### Error: "Execution failed for task ':app:compileFlutterBuildDebug'"

This often happens with **spaces in the path** (e.g., `C:\Users\My Name\`).

**Solutions:**
1. Move project to a path without spaces: `C:\projects\run_activity`
2. Or use the 8.3 DOS path format in `local.properties`

### Error: "Permission denied" or "Access denied"

**Run as Administrator:**
```powershell
# Right-click PowerShell → Run as Administrator
cd path\to\run_activity
flutter clean
flutter pub get
flutter run
```

### Error: Package compatibility issues

```powershell
# Force update dependencies
flutter pub upgrade
flutter pub get
```

---

## 📱 First Run Checklist

- [ ] Flutter doctor shows no critical errors
- [ ] Java 17+ is installed and JAVA_HOME is set
- [ ] Gradle cache is cleaned
- [ ] Google Maps API key is configured
- [ ] `flutter pub get` runs successfully
- [ ] Android emulator or device is connected
- [ ] Location permissions are granted on device

---

## 🎯 Quick Setup Script

Save this as `setup.ps1` and run it on a new computer:

```powershell
# Quick Setup Script for Run Activity App
Write-Host "🚀 Setting up Run Activity App..." -ForegroundColor Green

# Clean Gradle
Write-Host "`n1. Cleaning Gradle cache..." -ForegroundColor Yellow
Remove-Item -Recurse -Force "$env:USERPROFILE\.gradle\caches" -ErrorAction SilentlyContinue
Remove-Item -Recurse -Force "$env:USERPROFILE\.gradle\daemon" -ErrorAction SilentlyContinue
Remove-Item -Recurse -Force "$env:USERPROFILE\.gradle\native" -ErrorAction SilentlyContinue

# Clean Flutter
Write-Host "2. Cleaning Flutter project..." -ForegroundColor Yellow
flutter clean

# Clean Android
Write-Host "3. Cleaning Android build..." -ForegroundColor Yellow
Remove-Item -Recurse -Force android\.gradle -ErrorAction SilentlyContinue
Remove-Item -Recurse -Force android\build -ErrorAction SilentlyContinue

# Update Gradle
Write-Host "4. Updating Gradle wrapper..." -ForegroundColor Yellow
cd android
./gradlew wrapper --gradle-version=8.3
cd ..

# Get dependencies
Write-Host "5. Getting Flutter dependencies..." -ForegroundColor Yellow
flutter pub get

# Doctor check
Write-Host "6. Running Flutter doctor..." -ForegroundColor Yellow
flutter doctor

Write-Host "`n✅ Setup complete! Now run: flutter run" -ForegroundColor Green
```

Run it:
```powershell
powershell -ExecutionPolicy Bypass -File .\setup.ps1
```

---

## 🔒 Permissions

On first run, the app will request:
- **Location permissions** (required for tracking)
- **Notification permissions** (for background tracking)

See [BACKGROUND_TRACKING.md](BACKGROUND_TRACKING.md) for background tracking setup.

---

## 💡 Tips

1. **Always run `flutter clean` first** when setting up on a new computer
2. **Delete `.gradle` folder** if you get native DLL errors
3. **Check Java version** - Gradle 8.x requires Java 17+
4. **Avoid spaces in file paths** (use `C:\projects\` instead of `C:\Users\My Name\`)
5. **Update your Google Maps API key** - don't use the one in the repo!

---

## 📞 Need Help?

If you still encounter issues:
1. Check the error message carefully
2. Run `flutter doctor -v` and fix all reported issues
3. Make sure you're using compatible versions:
   - Flutter: 3.0+
   - Gradle: 8.3+
   - Java/JDK: 17+
   - Android SDK: 33+

---

## 🌐 Platform-Specific Notes

### Windows
- Use PowerShell (not Command Prompt)
- May need to run as Administrator for first build
- Antivirus might block Gradle - add exception

### macOS/Linux
```bash
# Clean Gradle
rm -rf ~/.gradle/caches ~/.gradle/daemon ~/.gradle/native

# Clean project
flutter clean
rm -rf android/.gradle android/build

# Update Gradle
cd android
./gradlew wrapper --gradle-version=8.3
cd ..

# Run
flutter pub get
flutter run
```

---

**Last Updated:** September 30, 2025

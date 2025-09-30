# Building APK for Distribution

This guide explains how to build an APK file of the Run Activity app that you can share with others.

## 📱 Build Types

### 1. **Debug APK** - For Testing
- Larger file size (~50-80 MB)
- Includes debugging symbols
- Easy to build (no signing required)
- ⚠️ Not optimized for performance

### 2. **Release APK** - For Distribution
- Smaller file size (~15-30 MB)
- Optimized and minified
- Requires app signing
- ✅ Recommended for sharing

---

## 🚀 Quick Build Commands

### **Debug APK** (Fastest - for testing only)
```powershell
flutter build apk --debug
```
**Output:** `build/app/outputs/flutter-apk/app-debug.apk`

### **Release APK** (Recommended - for distribution)
```powershell
flutter build apk --release
```
**Output:** `build/app/outputs/flutter-apk/app-release.apk`

### **Split APKs by Architecture** (Smaller files)
```powershell
flutter build apk --split-per-abi --release
```
**Output:** 
- `build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk` (32-bit ARM)
- `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` (64-bit ARM)
- `build/app/outputs/flutter-apk/app-x86_64-release.apk` (Intel/AMD)

---

## 📦 Step-by-Step: Build Release APK

### Step 1: Clean Previous Builds
```powershell
flutter clean
flutter pub get
```

### Step 2: Build the APK
```powershell
# Single APK (universal - works on all devices)
flutter build apk --release

# OR split by architecture (smaller files)
flutter build apk --split-per-abi --release
```

### Step 3: Find Your APK
Navigate to:
```
build/app/outputs/flutter-apk/
```

Files:
- `app-release.apk` - Universal APK (recommended)
- `app-arm64-v8a-release.apk` - For most modern phones
- `app-armeabi-v7a-release.apk` - For older phones

### Step 4: Share the APK
- Upload to Google Drive
- Send via email/messaging
- Host on your website
- Upload to APK distribution sites

---

## 🔐 App Signing (Optional but Recommended)

For production apps, you should sign your APK with your own keystore.

### Generate a Keystore

```powershell
keytool -genkey -v -keystore run-activity-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias run-activity
```

This will ask for:
- Password (remember this!)
- Your name/organization
- Location details

### Configure Signing

Create `android/key.properties`:
```properties
storePassword=YOUR_PASSWORD
keyPassword=YOUR_PASSWORD
keyAlias=run-activity
storeFile=C:/path/to/run-activity-key.jks
```

Edit `android/app/build.gradle.kts`:

```kotlin
// Add before android block
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    // ... existing config ...
    
    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String
            keyPassword = keystoreProperties["keyPassword"] as String
            storeFile = file(keystoreProperties["storeFile"] as String)
            storePassword = keystoreProperties["storePassword"] as String
        }
    }
    
    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
            // ... existing config ...
        }
    }
}
```

**IMPORTANT:** Add to `.gitignore`:
```
android/key.properties
*.jks
*.keystore
```

---

## 🛠️ Build Script

Save this as `build-apk.ps1`:

```powershell
Write-Host "Building Run Activity APK..." -ForegroundColor Cyan
Write-Host ""

# Clean
Write-Host "[1/3] Cleaning project..." -ForegroundColor Yellow
flutter clean | Out-Null
Write-Host "OK Cleaned" -ForegroundColor Green

# Get dependencies
Write-Host "`n[2/3] Getting dependencies..." -ForegroundColor Yellow
flutter pub get | Out-Null
Write-Host "OK Dependencies ready" -ForegroundColor Green

# Build
Write-Host "`n[3/3] Building APK..." -ForegroundColor Yellow
Write-Host "This may take 2-5 minutes..." -ForegroundColor Gray
flutter build apk --release

Write-Host "`n======================================" -ForegroundColor Cyan
Write-Host "Build Complete!" -ForegroundColor Green
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "APK Location:" -ForegroundColor Yellow
Write-Host "build\app\outputs\flutter-apk\app-release.apk" -ForegroundColor White
Write-Host ""
Write-Host "File Size:" -ForegroundColor Yellow
$apkPath = "build\app\outputs\flutter-apk\app-release.apk"
if (Test-Path $apkPath) {
    $size = (Get-Item $apkPath).Length / 1MB
    Write-Host "$([math]::Round($size, 2)) MB" -ForegroundColor White
}
Write-Host ""
```

Run it:
```powershell
powershell -ExecutionPolicy Bypass -File .\build-apk.ps1
```

---

## 📊 APK Size Optimization

### Reduce APK Size

**1. Use Split APKs** (recommended for sharing)
```powershell
flutter build apk --split-per-abi --release
```
Each APK will be ~50% smaller!

**2. Enable ProGuard/R8** (code shrinking)
Already enabled in `android/app/build.gradle.kts`:
```kotlin
buildTypes {
    release {
        isMinifyEnabled = true
        isShrinkResources = true
        proguardFiles(...)
    }
}
```

**3. Remove unused resources**
```powershell
flutter build apk --release --target-platform android-arm64
```

---

## 🚨 Common Build Errors

### Error: "Execution failed for task ':app:lintVitalRelease'"
```powershell
# Disable lint checks temporarily
# Edit android/app/build.gradle.kts
android {
    lintOptions {
        checkReleaseBuilds = false
    }
}
```

### Error: "AAPT: error: resource android:attr/lStar not found"
```powershell
# Update compileSdk in android/app/build.gradle.kts
android {
    compileSdk = 34  // or higher
}
```

### Error: "Gradle task assembleRelease failed"
```powershell
# Clean and rebuild
flutter clean
flutter pub get
flutter build apk --release --verbose
```

---

## 📤 Distribution Methods

### **Method 1: Google Drive**
1. Upload APK to Google Drive
2. Right-click → Share → Get link
3. Send link to users
4. They download and install

### **Method 2: Firebase App Distribution**
```powershell
# Install Firebase CLI
npm install -g firebase-tools

# Login
firebase login

# Upload
firebase appdistribution:distribute build/app/outputs/flutter-apk/app-release.apk --app YOUR_APP_ID
```

### **Method 3: Direct Transfer**
- Email (if under 25 MB)
- Bluetooth
- USB transfer
- Messaging apps

### **Method 4: APK Mirror Sites**
- APKPure
- APKMirror
- F-Droid (open source)

---

## ⚙️ Build Configuration

### Current App Details
- **Package Name:** `com.example.run_activity`
- **Min SDK:** 21 (Android 5.0+)
- **Target SDK:** 34 (Android 14)
- **Version:** Check `pubspec.yaml`

### Update Version
Edit `pubspec.yaml`:
```yaml
version: 1.0.0+1
# Format: MAJOR.MINOR.PATCH+BUILD_NUMBER
```

Then rebuild:
```powershell
flutter build apk --release
```

---

## 🎯 Best Practices for Sharing

✅ **DO:**
- Build release APK (not debug)
- Test on multiple devices before sharing
- Use split APKs for smaller downloads
- Sign with your own keystore
- Update version number for each build
- Include app icon and name

❌ **DON'T:**
- Share debug APKs (too large, slow)
- Commit keystores to Git
- Use default signing (create your own)
- Share APKs with hardcoded API keys

---

## 📱 Installation Instructions for Users

Share these instructions with APK recipients:

1. **Enable Unknown Sources**
   - Settings → Security → Unknown Sources → Enable
   - OR: Settings → Apps → Special Access → Install Unknown Apps

2. **Download APK**
   - Open the link you sent them
   - Download the APK file

3. **Install**
   - Tap the downloaded APK
   - Tap "Install"
   - Grant permissions when requested

4. **First Run**
   - Open the app
   - Grant location permissions
   - Grant notification permissions (for background tracking)
   - Enjoy tracking your activities!

---

## 🏪 Publishing to Google Play Store

For official distribution:

1. **Create Google Play Console account** ($25 one-time fee)
2. **Build App Bundle** (not APK):
   ```powershell
   flutter build appbundle --release
   ```
3. **Upload** `build/app/outputs/bundle/release/app-release.aab`
4. **Fill in store listing**
5. **Submit for review**

See: https://docs.flutter.dev/deployment/android

---

## 💡 Tips

- **Universal APK** = Works on all devices, larger size
- **Split APK** = Smaller files, user picks correct architecture
- **App Bundle (.aab)** = Only for Google Play Store
- **Build time** = Usually 2-5 minutes for release builds
- **Test first** = Always install and test APK before sharing!

---

**Need help?** See [SETUP_NEW_COMPUTER.md](SETUP_NEW_COMPUTER.md) for troubleshooting.

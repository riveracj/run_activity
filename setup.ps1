# Quick Setup Script for Run Activity App
# Run this after cloning the repository on a new computer

Write-Host "======================================" -ForegroundColor Cyan
Write-Host "  Run Activity App - Setup Script    " -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""

# Check if Flutter is installed
Write-Host "Checking Flutter installation..." -ForegroundColor Yellow
try {
    $flutterVersion = flutter --version 2>&1 | Select-String "Flutter" | Select-Object -First 1
    Write-Host "OK Flutter found: $flutterVersion" -ForegroundColor Green
} catch {
    Write-Host "ERROR Flutter not found! Please install Flutter first." -ForegroundColor Red
    Write-Host "  Download from: https://docs.flutter.dev/get-started/install" -ForegroundColor Yellow
    exit 1
}

# Check Java installation
Write-Host "`nChecking Java installation..." -ForegroundColor Yellow
try {
    $javaVersion = java -version 2>&1 | Select-String "version" | Select-Object -First 1
    Write-Host "OK Java found: $javaVersion" -ForegroundColor Green
} catch {
    Write-Host "ERROR Java not found! Please install JDK 17+." -ForegroundColor Red
    exit 1
}

# Step 1: Clean Gradle cache
Write-Host "`n[1/7] Cleaning Gradle cache..." -ForegroundColor Yellow
Remove-Item -Recurse -Force "$env:USERPROFILE\.gradle\caches" -ErrorAction SilentlyContinue
Remove-Item -Recurse -Force "$env:USERPROFILE\.gradle\daemon" -ErrorAction SilentlyContinue
Remove-Item -Recurse -Force "$env:USERPROFILE\.gradle\native" -ErrorAction SilentlyContinue
Write-Host "OK Gradle cache cleaned" -ForegroundColor Green

# Step 2: Stop Gradle daemon
Write-Host "`n[2/7] Stopping Gradle daemon..." -ForegroundColor Yellow
try {
    Push-Location android
    ./gradlew --stop 2>&1 | Out-Null
    Pop-Location
    Write-Host "OK Gradle daemon stopped" -ForegroundColor Green
} catch {
    Write-Host "INFO Gradle daemon not running" -ForegroundColor Gray
    Pop-Location
}

# Step 3: Clean Flutter project
Write-Host "`n[3/7] Cleaning Flutter project..." -ForegroundColor Yellow
flutter clean | Out-Null
Write-Host "OK Flutter project cleaned" -ForegroundColor Green

# Step 4: Clean Android build
Write-Host "`n[4/7] Cleaning Android build folders..." -ForegroundColor Yellow
Remove-Item -Recurse -Force android\.gradle -ErrorAction SilentlyContinue
Remove-Item -Recurse -Force android\build -ErrorAction SilentlyContinue
Write-Host "OK Android build cleaned" -ForegroundColor Green

# Step 5: Update Gradle wrapper
Write-Host "`n[5/7] Updating Gradle wrapper to 8.3..." -ForegroundColor Yellow
try {
    Push-Location android
    ./gradlew wrapper --gradle-version=8.3 --distribution-type=all 2>&1 | Out-Null
    Pop-Location
    Write-Host "OK Gradle wrapper updated" -ForegroundColor Green
} catch {
    Write-Host "WARN Could not update Gradle wrapper (continuing...)" -ForegroundColor Gray
    Pop-Location
}

# Step 6: Get Flutter dependencies
Write-Host "`n[6/7] Getting Flutter dependencies..." -ForegroundColor Yellow
flutter pub get
Write-Host "OK Dependencies downloaded" -ForegroundColor Green

# Step 7: Run Flutter doctor
Write-Host "`n[7/7] Running Flutter doctor..." -ForegroundColor Yellow
Write-Host "----------------------------------------" -ForegroundColor Gray
flutter doctor
Write-Host "----------------------------------------" -ForegroundColor Gray

# Final instructions
Write-Host "`n======================================" -ForegroundColor Cyan
Write-Host "  Setup Complete!                     " -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "IMPORTANT REMINDERS:" -ForegroundColor Yellow
Write-Host ""
Write-Host "1. Configure your Google Maps API key:" -ForegroundColor White
Write-Host "   - Edit: android/app/src/main/AndroidManifest.xml" -ForegroundColor Gray
Write-Host "   - Replace the API key with your own" -ForegroundColor Gray
Write-Host "   - See GOOGLE_MAPS_SETUP.md for details" -ForegroundColor Gray
Write-Host ""
Write-Host "2. Connect a device or start an emulator:" -ForegroundColor White
Write-Host "   flutter devices" -ForegroundColor Gray
Write-Host ""
Write-Host "3. Run the app:" -ForegroundColor White
Write-Host "   flutter run" -ForegroundColor Gray
Write-Host ""
Write-Host "If you still get errors:" -ForegroundColor Cyan
Write-Host "   - Restart your computer" -ForegroundColor Gray
Write-Host "   - Run flutter clean again" -ForegroundColor Gray
Write-Host "   - Check JAVA_HOME points to JDK 17+" -ForegroundColor Gray
Write-Host "   - See SETUP_NEW_COMPUTER.md for detailed troubleshooting" -ForegroundColor Gray
Write-Host ""
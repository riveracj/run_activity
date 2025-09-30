# Build APK Script for Run Activity App

param(
    [Parameter(Mandatory=$false)]
    [ValidateSet("debug", "release", "split")]
    [string]$BuildType = "release"
)

Write-Host "======================================" -ForegroundColor Cyan
Write-Host "  Run Activity - APK Builder         " -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""

# Step 1: Clean
Write-Host "[1/3] Cleaning project..." -ForegroundColor Yellow
flutter clean | Out-Null
Write-Host "OK Cleaned" -ForegroundColor Green

# Step 2: Get dependencies
Write-Host "`n[2/3] Getting dependencies..." -ForegroundColor Yellow
flutter pub get | Out-Null
Write-Host "OK Dependencies ready" -ForegroundColor Green

# Step 3: Build
Write-Host "`n[3/3] Building APK ($BuildType)..." -ForegroundColor Yellow
Write-Host "This may take 2-5 minutes..." -ForegroundColor Gray
Write-Host ""

$buildSuccess = $false
$apkPath = ""

try {
    switch ($BuildType) {
        "debug" {
            Write-Host "Building debug APK..." -ForegroundColor Cyan
            flutter build apk --debug
            $apkPath = "build\app\outputs\flutter-apk\app-debug.apk"
            $buildSuccess = $true
        }
        "release" {
            Write-Host "Building release APK..." -ForegroundColor Cyan
            flutter build apk --release
            $apkPath = "build\app\outputs\flutter-apk\app-release.apk"
            $buildSuccess = $true
        }
        "split" {
            Write-Host "Building split APKs (one per architecture)..." -ForegroundColor Cyan
            flutter build apk --split-per-abi --release
            $buildSuccess = $true
        }
    }
} catch {
    Write-Host "`nERROR Build failed!" -ForegroundColor Red
    Write-Host "Error: $_" -ForegroundColor Red
    exit 1
}

if ($buildSuccess) {
    Write-Host "`n======================================" -ForegroundColor Cyan
    Write-Host "  Build Complete!                     " -ForegroundColor Cyan
    Write-Host "======================================" -ForegroundColor Cyan
    Write-Host ""
    
    if ($BuildType -eq "split") {
        Write-Host "APK Files Created:" -ForegroundColor Yellow
        Write-Host ""
        
        $apkFiles = @(
            "build\app\outputs\flutter-apk\app-armeabi-v7a-release.apk",
            "build\app\outputs\flutter-apk\app-arm64-v8a-release.apk",
            "build\app\outputs\flutter-apk\app-x86_64-release.apk"
        )
        
        foreach ($file in $apkFiles) {
            if (Test-Path $file) {
                $fileName = Split-Path $file -Leaf
                $size = (Get-Item $file).Length / 1MB
                $arch = if ($fileName -match "armeabi-v7a") { "(32-bit ARM - Older phones)" }
                        elseif ($fileName -match "arm64-v8a") { "(64-bit ARM - Most modern phones)" }
                        elseif ($fileName -match "x86_64") { "(Intel/AMD - Emulators)" }
                        else { "" }
                
                Write-Host "  - $fileName" -ForegroundColor White
                Write-Host "    Size: $([math]::Round($size, 2)) MB $arch" -ForegroundColor Gray
            }
        }
    } else {
        Write-Host "APK Location:" -ForegroundColor Yellow
        Write-Host "$apkPath" -ForegroundColor White
        Write-Host ""
        
        if (Test-Path $apkPath) {
            Write-Host "File Size:" -ForegroundColor Yellow
            $size = (Get-Item $apkPath).Length / 1MB
            Write-Host "$([math]::Round($size, 2)) MB" -ForegroundColor White
        }
    }
    
    Write-Host ""
    Write-Host "Next Steps:" -ForegroundColor Cyan
    Write-Host "1. Test the APK on a real device" -ForegroundColor Gray
    Write-Host "2. Share via Google Drive, email, or direct transfer" -ForegroundColor Gray
    Write-Host "3. Users must enable 'Install Unknown Apps' to install" -ForegroundColor Gray
    Write-Host ""
    
    # Open output folder
    Write-Host "Opening APK folder..." -ForegroundColor Yellow
    Start-Process "build\app\outputs\flutter-apk"
}

@echo off
echo ========================================
echo Teacher Grocery Tracker - APK Builder
echo ========================================
echo.

echo Checking Flutter installation...
flutter --version
if %errorlevel% neq 0 (
    echo ERROR: Flutter not found. Please install Flutter first.
    pause
    exit /b 1
)

echo.
echo Checking Android setup...
flutter doctor
if %errorlevel% neq 0 (
    echo WARNING: Android setup issues detected.
    echo Please run: flutter doctor --android-licenses
    echo.
)

echo.
echo Cleaning project...
flutter clean

echo.
echo Getting dependencies...
flutter pub get

echo.
echo Building release APK...
echo This may take 5-10 minutes...
flutter build apk --release

if %errorlevel% equ 0 (
    echo.
    echo ========================================
    echo ✅ APK BUILD SUCCESSFUL!
    echo ========================================
    echo.
    echo APK Location: build\app\outputs\flutter-apk\app-release.apk
    echo.
    echo You can now:
    echo 1. Transfer the APK to your Android device
    echo 2. Enable "Install from Unknown Sources"
    echo 3. Install the APK
    echo.
) else (
    echo.
    echo ========================================
    echo ❌ APK BUILD FAILED
    echo ========================================
    echo.
    echo Common solutions:
    echo 1. Enable Windows Developer Mode
    echo 2. Run: flutter doctor --android-licenses
    echo 3. Use Android Studio instead
    echo.
)

echo Press any key to exit...
pause >nul

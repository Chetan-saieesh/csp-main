@echo off
echo ========================================
echo Teacher Grocery Tracker - APK Builder
echo ========================================
echo.

echo Step 1: Cleaning project...
flutter clean
if %errorlevel% neq 0 (
    echo ERROR: Flutter clean failed
    pause
    exit /b 1
)

echo.
echo Step 2: Getting dependencies...
flutter pub get
if %errorlevel% neq 0 (
    echo ERROR: Flutter pub get failed
    pause
    exit /b 1
)

echo.
echo Step 3: Fixing Gradle cache...
if exist "%USERPROFILE%\.gradle\wrapper\dists" (
    echo Removing corrupted Gradle cache...
    rmdir /s /q "%USERPROFILE%\.gradle\wrapper\dists"
)

echo.
echo Step 4: Setting Java environment...
set JAVA_HOME=C:\Program Files\Android\Android Studio\jbr
echo JAVA_HOME set to: %JAVA_HOME%

echo.
echo Step 5: Building APK...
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
    echo You can now install this APK on your Android device!
    echo.
) else (
    echo.
    echo ========================================
    echo ❌ APK BUILD FAILED
    echo ========================================
    echo.
    echo RECOMMENDED SOLUTION:
    echo 1. Open Android Studio
    echo 2. Open this project folder
    echo 3. Build → Build Bundle(s) / APK(s) → Build APK(s)
    echo.
    echo ALTERNATIVE:
    echo Use the web version at: build\web\
    echo It can be installed as PWA on Android devices.
    echo.
)

echo Press any key to exit...
pause >nul

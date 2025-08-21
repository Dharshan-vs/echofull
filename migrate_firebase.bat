@echo off
echo ========================================
echo ECHO App Firebase Migration Helper
echo ========================================
echo.

echo This script will help you migrate to a new Firebase project.
echo.

echo Step 1: Create New Firebase Project
echo - Go to: https://console.firebase.google.com/
echo - Sign in with NEW Google account
echo - Create project with name: ECHO-App-Production
echo - Enable Google Analytics
echo.

echo Step 2: Add Apps to New Project
echo Android App:
echo - Package: com.example.echo_app
echo - Download google-services.json
echo.
echo iOS App:
echo - Bundle ID: com.example.echoApp
echo - Download GoogleService-Info.plist
echo.

echo Step 3: Replace Configuration Files
echo - Copy new google-services.json to android/app/
echo - Copy new GoogleService-Info.plist to ios/Runner/
echo.

echo Step 4: Update firebase_options.dart
echo - Replace all placeholder values with actual values
echo - Or use FlutterFire CLI: flutterfire configure
echo.

echo Step 5: Test Migration
echo - Run: flutter clean
echo - Run: flutter pub get
echo - Test on Android: flutter run -d android
echo - Test on iOS: flutter run -d ios
echo.

echo Press any key to continue...
pause >nul

echo.
echo Migration guide saved as: FIREBASE_MIGRATION_GUIDE.md
echo.
echo Good luck with your migration!
pause


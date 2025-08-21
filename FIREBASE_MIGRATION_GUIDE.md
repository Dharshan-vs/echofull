# ECHO App Firebase Migration Guide

## Overview
This guide will help you migrate the ECHO Flutter app from the current Firebase project (`echo-test-type`) to a brand-new Firebase project under a different Google account.

## Current Firebase Project Details
- **Project ID**: `echo-test-type`
- **Project Number**: `948660682878`
- **Services**: Auth, Firestore, Storage, Analytics, Messaging

## Migration Steps

### 1. Create New Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Sign in with the **NEW** Google account
3. Click "Create a project"
4. Enter project name: `ECHO-App-Production` (or your preferred name)
5. Enable Google Analytics (recommended)
6. Choose Analytics account or create new one
7. Click "Create project"

### 2. Add Android App to New Project
1. In the new Firebase project, click "Add app" → Android
2. **Package name**: `com.example.echo_app`
3. **App nickname**: `ECHO Android App`
4. **Debug signing certificate SHA-1**: (optional for now)
5. Click "Register app"
6. Download the new `google-services.json` file
7. Replace the placeholder file in `android/app/google-services.json`

### 3. Add iOS App to New Project
1. In the new Firebase project, click "Add app" → iOS
2. **Bundle ID**: `com.example.echoApp`
3. **App nickname**: `ECHO iOS App`
4. **App Store ID**: (leave blank for now)
5. Click "Register app"
6. Download the new `GoogleService-Info.plist` file
7. Replace the placeholder file in `ios/Runner/GoogleService-Info.plist`

### 4. Add Web App to New Project (if needed)
1. In the new Firebase project, click "Add app" → Web
2. **App nickname**: `ECHO Web App`
3. **Firebase Hosting**: (optional)
4. Click "Register app"
5. Note the config values for later use

### 5. Configure Firebase Services

#### Authentication
1. Go to Authentication → Sign-in method
2. Enable the sign-in methods your app uses:
   - Email/Password
   - Google Sign-in
   - Apple Sign-in (for iOS)
3. Add your authorized domains

#### Firestore Database
1. Go to Firestore Database
2. Click "Create database"
3. Choose security mode: "Start in test mode" (for development)
4. Choose location (select closest to your users)
5. **Important**: Update Firestore security rules if needed

#### Storage
1. Go to Storage
2. Click "Get started"
3. Choose security mode: "Start in test mode" (for development)
4. Choose location (same as Firestore)

#### Cloud Messaging (FCM)
1. Go to Project settings → Cloud Messaging
2. Note the Server key and Sender ID
3. These will be used in your app configuration

### 6. Update Configuration Files

#### Replace Placeholder Values
In the following files, replace all placeholder values with actual values from your new Firebase project:

**android/app/google-services.json**
- `<NEW_PROJECT_NUMBER>` → Your new project number
- `<NEW_FIREBASE_PROJECT_ID>` → Your new project ID
- `<NEW_ANDROID_APP_ID>` → Your new Android app ID
- `<NEW_OAUTH_CLIENT_ID>` → Your new OAuth client ID
- `<NEW_ANDROID_API_KEY>` → Your new Android API key

**ios/Runner/GoogleService-Info.plist**
- `<NEW_OAUTH_CLIENT_ID>` → Your new OAuth client ID
- `<NEW_REVERSED_CLIENT_ID>` → Your new reversed client ID
- `<NEW_IOS_API_KEY>` → Your new iOS API key
- `<NEW_PROJECT_NUMBER>` → Your new project number
- `<NEW_FIREBASE_PROJECT_ID>` → Your new project ID
- `<NEW_IOS_APP_ID>` → Your new iOS app ID

**lib/firebase_options.dart**
- `<NEW_WEB_API_KEY>` → Your new web API key
- `<NEW_PROJECT_NUMBER>` → Your new project number
- `<NEW_WEB_APP_ID>` → Your new web app ID
- `<NEW_FIREBASE_PROJECT_ID>` → Your new project ID
- `<NEW_MEASUREMENT_ID>` → Your new measurement ID
- `<NEW_ANDROID_API_KEY>` → Your new Android API key
- `<NEW_ANDROID_APP_ID>` → Your new Android app ID
- `<NEW_IOS_API_KEY>` → Your new iOS API key
- `<NEW_IOS_APP_ID>` → Your new iOS app ID
- `<NEW_WINDOWS_APP_ID>` → Your new Windows app ID
- `<NEW_WINDOWS_MEASUREMENT_ID>` → Your new Windows measurement ID

### 7. Alternative: Use FlutterFire CLI (Recommended)

Instead of manually updating the files, you can use the FlutterFire CLI:

1. Install FlutterFire CLI:
   ```bash
   dart pub global activate flutterfire_cli
   ```

2. Configure your new Firebase project:
   ```bash
   flutterfire configure --project=<NEW_FIREBASE_PROJECT_ID>
   ```

3. This will automatically:
   - Generate new `firebase_options.dart`
   - Download new `google-services.json`
   - Download new `GoogleService-Info.plist`
   - Update all configuration files

### 8. Test the Migration

1. Clean and rebuild the project:
   ```bash
   flutter clean
   flutter pub get
   ```

2. Test on Android:
   ```bash
   flutter run -d android
   ```

3. Test on iOS:
   ```bash
   flutter run -d ios
   ```

4. Verify Firebase services are working:
   - Authentication
   - Firestore operations
   - Storage uploads/downloads
   - Push notifications (if enabled)

### 9. Update Environment Variables (if using CI/CD)

If you're using CI/CD pipelines, update any environment variables:
- `FIREBASE_PROJECT_ID`
- `FIREBASE_API_KEY`
- `FIREBASE_APP_ID`

## Important Notes

### Data Migration
- **User accounts**: Users will need to create new accounts in the new project
- **Firestore data**: You'll need to export/import data if you want to preserve it
- **Storage files**: Files will need to be re-uploaded to the new project

### Security Rules
- Update Firestore security rules for the new project
- Update Storage security rules for the new project
- Test authentication flows thoroughly

### Analytics
- New project will start with fresh analytics data
- Consider setting up custom events and user properties

## Troubleshooting

### Common Issues
1. **Build errors**: Ensure all configuration files are properly updated
2. **Authentication failures**: Check OAuth client IDs and API keys
3. **Database connection issues**: Verify Firestore rules and project ID
4. **Storage access denied**: Check Storage security rules

### Verification Steps
1. Check Firebase console for any error messages
2. Verify app registration in project settings
3. Test each Firebase service individually
4. Check app logs for Firebase initialization errors

## Support
If you encounter issues during migration:
1. Check Firebase console error logs
2. Verify all configuration values are correct
3. Ensure app bundle IDs match exactly
4. Test with a simple Firebase operation first

## Migration Checklist
- [ ] Create new Firebase project
- [ ] Add Android app
- [ ] Add iOS app
- [ ] Add Web app (if needed)
- [ ] Configure Firebase services
- [ ] Update configuration files
- [ ] Test authentication
- [ ] Test Firestore operations
- [ ] Test Storage operations
- [ ] Test push notifications (if enabled)
- [ ] Update CI/CD variables (if applicable)
- [ ] Verify production deployment

## Post-Migration
After successful migration:
1. Monitor Firebase console for any errors
2. Set up proper security rules
3. Configure monitoring and alerts
4. Update team documentation
5. Consider setting up backup strategies


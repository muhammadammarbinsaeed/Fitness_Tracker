# Firebase Setup Guide for Gym App

This guide will walk you through setting up Firebase for your Gym App step by step.

## Prerequisites

- A Google account
- Flutter SDK installed
- Android Studio or Xcode (for iOS)

## Step 1: Create a Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click **"Add project"** or **"Create a project"**
3. Enter project name: `gym-app` (or your preferred name)
4. Click **"Continue"**
5. Choose whether to enable Google Analytics (recommended for production)
6. If enabled, select or create a Google Analytics account
7. Click **"Create project"**
8. Wait for the project to be created (takes about 30 seconds)
9. Click **"Continue"** when ready

## Step 2: Register Android App

### 2.1 Add Android App to Firebase

1. In the Firebase Console, click the **Android icon** (or "Add app")
2. Enter the following details:
   - **Android package name**: `com.example.gym_app`
   - **App nickname** (optional): `Gym App Android`
   - **Debug signing certificate SHA-1** (optional, but needed for Google Sign-In later)
3. Click **"Register app"**

### 2.2 Download Configuration File

1. Download the `google-services.json` file
2. Place it in the `android/app/` directory of your Flutter project
   ```
   Gym App/
   └── android/
       └── app/
           └── google-services.json  ← Place here
   ```

### 2.3 Add Firebase SDK (Already configured in build.gradle files)

The following is already set up in the project files:

In `android/build.gradle`:
```gradle
classpath 'com.google.gms:google-services:4.4.0'
```

In `android/app/build.gradle`:
```gradle
apply plugin: 'com.google.gms.google-services'
```

### 2.4 Get SHA-1 Certificate (Optional, for future features)

To get your SHA-1 certificate for debug builds:

**Windows:**
```bash
cd android
./gradlew signingReport
```

**Mac/Linux:**
```bash
cd android
./gradlew signingReport
```

Look for the SHA-1 under "Variant: debug" and add it to your Firebase Android app settings.

## Step 3: Register iOS App

### 3.1 Add iOS App to Firebase

1. In the Firebase Console, click the **iOS icon** (or "Add app")
2. Enter the following details:
   - **iOS bundle ID**: `com.example.gymApp`
   - **App nickname** (optional): `Gym App iOS`
3. Click **"Register app"**

### 3.2 Download Configuration File

1. Download the `GoogleService-Info.plist` file
2. Open your iOS project in Xcode:
   ```bash
   open ios/Runner.xcworkspace
   ```
3. Drag and drop `GoogleService-Info.plist` into the `Runner` folder in Xcode
4. Make sure **"Copy items if needed"** is checked
5. Make sure the file is added to the `Runner` target

## Step 4: Enable Firebase Services

### 4.1 Enable Authentication

1. In Firebase Console, go to **Build** → **Authentication**
2. Click **"Get started"**
3. Go to the **"Sign-in method"** tab
4. Click on **"Email/Password"**
5. Toggle **"Enable"** to ON
6. Click **"Save"**

### 4.2 Enable Firestore Database

1. In Firebase Console, go to **Build** → **Firestore Database**
2. Click **"Create database"**
3. Choose **"Start in test mode"** (for development)
   - Test mode allows read/write access for 30 days
   - We'll update security rules later
4. Select a location closest to your users (e.g., `us-central`, `europe-west`, `asia-southeast`)
5. Click **"Enable"**

### 4.3 Enable Storage (Optional, for profile pictures)

1. In Firebase Console, go to **Build** → **Storage**
2. Click **"Get started"**
3. Choose **"Start in test mode"**
4. Use the same location as Firestore
5. Click **"Done"**

## Step 5: Update Firestore Security Rules (Important for Production)

After testing, update your Firestore security rules:

1. Go to **Firestore Database** → **Rules**
2. Replace the rules with:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users collection - users can only read/write their own data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Workouts collection - users can only access their own workouts
    match /workouts/{workoutId} {
      allow read, write: if request.auth != null && 
                            resource.data.userId == request.auth.uid;
      allow create: if request.auth != null && 
                       request.resource.data.userId == request.auth.uid;
    }
    
    // Exercises collection - all authenticated users can read
    match /exercises/{exerciseId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null; // Can be restricted to admin only
    }
  }
}
```

3. Click **"Publish"**

## Step 6: Update Storage Security Rules (If using Storage)

1. Go to **Storage** → **Rules**
2. Replace with:

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /users/{userId}/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

3. Click **"Publish"**

## Step 7: Initialize Default Exercises (One-time setup)

After your first successful login, you can initialize the exercise database:

1. Add this temporary button to your app (e.g., in ProfileScreen)
2. Call the `DatabaseService().initializeDefaultExercises()` method
3. This will populate the exercises collection with default exercises
4. Remove the button after running once

Or you can manually add exercises through Firebase Console:
1. Go to **Firestore Database**
2. Click **"Start collection"**
3. Collection ID: `exercises`
4. Add documents with fields: `id`, `name`, `muscleGroup`, `description`

## Step 8: Install Dependencies and Run

### 8.1 Install Flutter Dependencies

```bash
flutter pub get
```

### 8.2 For Android

```bash
flutter run
```

### 8.3 For iOS

```bash
cd ios
pod install
cd ..
flutter run
```

## Troubleshooting

### Android Issues

**Problem: Multidex Error**
```
Solution: Already configured in build.gradle with multiDexEnabled true
```

**Problem: Google Services Plugin Error**
```
Solution: Make sure google-services.json is in android/app/ directory
```

**Problem: Minimum SDK Version Error**
```
Solution: Already set to minSdkVersion 21 in build.gradle
```

### iOS Issues

**Problem: Pod Install Fails**
```bash
cd ios
rm -rf Pods Podfile.lock
pod deintegrate
pod install
```

**Problem: GoogleService-Info.plist Not Found**
```
Solution: Make sure the file is added to the Runner target in Xcode
```

### Firebase Issues

**Problem: Firebase Not Initialized**
```
Solution: Make sure Firebase.initializeApp() is called in main.dart before runApp()
```

**Problem: Permission Denied in Firestore**
```
Solution: Check your security rules and make sure test mode is enabled during development
```

**Problem: Authentication Error**
```
Solution: Make sure Email/Password authentication is enabled in Firebase Console
```

## Testing Your Setup

1. Run the app: `flutter run`
2. Try to sign up with a new account
3. If successful, you should see:
   - New user in Firebase Authentication
   - New document in Firestore `users` collection
4. Try logging in with the created account
5. Create a workout and verify it appears in Firestore

## Production Checklist

Before deploying to production:

- [ ] Update Firestore security rules (remove test mode)
- [ ] Update Storage security rules (if using)
- [ ] Add proper error handling
- [ ] Enable Google Analytics
- [ ] Set up Firebase App Check (for security)
- [ ] Configure proper backup rules
- [ ] Set up monitoring and alerts
- [ ] Test on real devices
- [ ] Generate release signing keys for Android
- [ ] Configure iOS provisioning profiles

## Additional Resources

- [Firebase Documentation](https://firebase.google.com/docs)
- [FlutterFire Documentation](https://firebase.flutter.dev/)
- [Firebase Console](https://console.firebase.google.com/)

## Support

If you encounter any issues:
1. Check the Firebase Console for error logs
2. Check Flutter console for error messages
3. Verify all configuration files are in correct locations
4. Ensure all Firebase services are enabled

---

**Note**: Remember to keep your `google-services.json` and `GoogleService-Info.plist` files secure and never commit them to public repositories if they contain sensitive information.

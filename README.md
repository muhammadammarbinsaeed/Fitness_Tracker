# Gym App - Flutter & Firebase

A comprehensive gym and fitness tracking application built with Flutter and Firebase.

## Features

- 🔐 **User Authentication** - Sign up, login, and password reset
- 💪 **Workout Tracking** - Log exercises, sets, reps, and weights
- 📊 **Progress Analytics** - Visual charts and statistics
- 📚 **Exercise Library** - Comprehensive exercise database with instructions
- 👤 **User Profile** - Personal information and fitness goals
- 🎯 **Goal Setting** - Set and track fitness goals

## Firebase Setup Steps

### 1. Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project" or "Create a project"
3. Enter project name: `gym-app` (or your preferred name)
4. Enable/disable Google Analytics (optional)
5. Click "Create project"

### 2. Register Your App

#### For Android:

1. In Firebase Console, click the Android icon
2. Enter Android package name: `com.example.gym_app`
3. Enter app nickname (optional): `Gym App`
4. Enter SHA-1 certificate (optional, needed for Google Sign-In)
5. Click "Register app"
6. Download `google-services.json`
7. Place it in `android/app/` directory

#### For iOS:

1. In Firebase Console, click the iOS icon
2. Enter iOS bundle ID: `com.example.gymApp`
3. Enter app nickname (optional): `Gym App`
4. Click "Register app"
5. Download `GoogleService-Info.plist`
6. Place it in `ios/Runner/` directory (using Xcode)

### 3. Configure Android

Edit `android/build.gradle`:
```gradle
buildscript {
    dependencies {
        classpath 'com.google.gms:google-services:4.4.0'
    }
}
```

Edit `android/app/build.gradle`:
```gradle
apply plugin: 'com.google.gms.google-services'

android {
    defaultConfig {
        minSdkVersion 21  // Update this
    }
}
```

### 4. Configure iOS

Edit `ios/Podfile`:
```ruby
platform :ios, '12.0'  # Update this line
```

### 5. Enable Firebase Services

In Firebase Console:

1. **Authentication**:
   - Go to Authentication → Sign-in method
   - Enable "Email/Password"
   - Click "Save"

2. **Firestore Database**:
   - Go to Firestore Database
   - Click "Create database"
   - Choose "Start in test mode" (for development)
   - Select a location
   - Click "Enable"

3. **Storage** (optional, for profile pictures):
   - Go to Storage
   - Click "Get started"
   - Choose "Start in test mode"
   - Click "Done"

### 6. Firestore Security Rules (Production)

Replace test mode rules with:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    match /workouts/{workoutId} {
      allow read, write: if request.auth != null && resource.data.userId == request.auth.uid;
    }
    match /exercises/{exerciseId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null;
    }
  }
}
```

### 7. Install Dependencies

```bash
flutter pub get
```

### 8. Run the App

```bash
# For Android
flutter run

# For iOS
cd ios
pod install
cd ..
flutter run
```

## Project Structure

```
lib/
├── main.dart
├── models/
│   ├── user_model.dart
│   ├── workout_model.dart
│   └── exercise_model.dart
├── services/
│   ├── auth_service.dart
│   ├── database_service.dart
│   └── storage_service.dart
├── providers/
│   ├── auth_provider.dart
│   └── workout_provider.dart
├── screens/
│   ├── auth/
│   ├── home/
│   ├── workout/
│   ├── exercises/
│   ├── progress/
│   └── profile/
├── widgets/
│   └── common/
└── utils/
    ├── constants.dart
    └── theme.dart
```

## Troubleshooting

### Common Issues:

1. **Multidex Error (Android)**:
   - Add to `android/app/build.gradle`:
   ```gradle
   defaultConfig {
       multiDexEnabled true
   }
   ```

2. **Pod Install Issues (iOS)**:
   ```bash
   cd ios
   pod deintegrate
   pod install
   ```

3. **Firebase Not Initialized**:
   - Ensure `Firebase.initializeApp()` is called in `main.dart`
   - Check that config files are in correct locations

## License

MIT License

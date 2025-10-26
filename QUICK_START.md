# Quick Start Guide - Gym App

Get your gym app up and running in minutes!

## Prerequisites

- Flutter SDK (3.0.0 or higher)
- Android Studio / Xcode
- Firebase account (free)

## Installation Steps

### 1. Install Dependencies

```bash
flutter pub get
```

### 2. Firebase Setup (Required)

Follow the detailed steps in `FIREBASE_SETUP_GUIDE.md` or quick steps below:

#### Quick Firebase Setup:

1. **Create Firebase Project**
   - Go to https://console.firebase.google.com/
   - Create new project named "gym-app"

2. **Add Android App**
   - Package name: `com.example.gym_app`
   - Download `google-services.json`
   - Place in `android/app/` folder

3. **Add iOS App** (if building for iOS)
   - Bundle ID: `com.example.gymApp`
   - Download `GoogleService-Info.plist`
   - Add to `ios/Runner/` in Xcode

4. **Enable Services in Firebase Console**
   - Authentication → Email/Password (Enable it)
   - Firestore Database → Create database (Start in test mode)
   - Storage → Get started (Start in test mode) [Optional]

### 3. Run the App

#### Android:
```bash
flutter run
```

#### iOS:
```bash
cd ios
pod install
cd ..
flutter run
```

## First Time Use

1. **Sign Up**
   - Open the app
   - Click "Sign Up"
   - Enter your name, email, and password
   - Create your account

2. **Initialize Exercises** (One-time)
   - After login, the app will work with default exercises
   - Exercises are automatically available from the predefined list

3. **Start Your First Workout**
   - Tap "Start Workout" on the home screen
   - Add exercises from the library
   - Log your sets, reps, and weights
   - Tap "Finish" to save

## Features Overview

### 🏠 Home Screen
- Quick workout start button
- Weekly statistics
- Recent workout history

### 💪 Exercises Library
- Browse exercises by muscle group
- Search functionality
- Detailed exercise information

### 📊 Progress Tracking
- Workout frequency charts
- Volume tracking
- Achievement badges
- Statistics by time period

### 👤 Profile
- Personal information
- Fitness goals
- Account settings

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/                   # Data models
│   ├── user_model.dart
│   ├── workout_model.dart
│   └── exercise_model.dart
├── services/                 # Firebase services
│   ├── auth_service.dart
│   └── database_service.dart
├── providers/                # State management
│   ├── auth_provider.dart
│   └── workout_provider.dart
├── screens/                  # UI screens
│   ├── auth/                # Login, signup
│   ├── home/                # Dashboard
│   ├── workout/             # Workout tracking
│   ├── exercises/           # Exercise library
│   ├── progress/            # Statistics
│   └── profile/             # User profile
├── widgets/                  # Reusable widgets
└── utils/                    # Constants, theme
```

## Common Issues & Solutions

### Issue: Firebase not initialized
**Solution**: Make sure you've added the Firebase config files:
- `android/app/google-services.json` for Android
- `ios/Runner/GoogleService-Info.plist` for iOS

### Issue: Build fails on Android
**Solution**: 
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter run
```

### Issue: Pod install fails on iOS
**Solution**:
```bash
cd ios
rm -rf Pods Podfile.lock
pod deintegrate
pod install
cd ..
```

### Issue: Permission denied in Firestore
**Solution**: Make sure Firestore is in "test mode" during development
- Go to Firebase Console → Firestore Database → Rules
- Ensure test mode rules are active

## Development Tips

### Hot Reload
Press `r` in the terminal while the app is running to hot reload changes.

### Debug Mode
The app runs in debug mode by default. For release builds:
```bash
flutter build apk --release  # Android
flutter build ios --release  # iOS
```

### Testing
1. Create a test account
2. Add sample workouts
3. Check Firestore Console to verify data is being saved
4. Test all navigation flows

## Customization

### Change App Name
Edit in:
- `pubspec.yaml` → `name`
- `android/app/src/main/AndroidManifest.xml` → `android:label`
- iOS: In Xcode, select Runner → General → Display Name

### Change Package Name
- Android: Update in `android/app/build.gradle`
- iOS: Update in Xcode project settings

### Modify Theme Colors
Edit `lib/utils/theme.dart`:
```dart
static const Color primaryColor = Color(0xFF6C63FF);
static const Color secondaryColor = Color(0xFF4CAF50);
```

## Next Steps

1. ✅ Complete Firebase setup
2. ✅ Run the app
3. ✅ Create your account
4. ✅ Log your first workout
5. 📱 Customize the app to your needs
6. 🚀 Deploy to Play Store / App Store

## Resources

- **Full Firebase Guide**: See `FIREBASE_SETUP_GUIDE.md`
- **README**: See `README.md` for detailed features
- **Flutter Docs**: https://flutter.dev/docs
- **Firebase Docs**: https://firebase.google.com/docs

## Support

For issues or questions:
1. Check `FIREBASE_SETUP_GUIDE.md` for detailed setup
2. Review error messages in the console
3. Check Firebase Console for service status
4. Verify all dependencies are installed

---

**Happy Coding! 💪🏋️‍♂️**

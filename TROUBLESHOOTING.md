# Troubleshooting Guide

## "An authentication error occurred"

If you're seeing this error, here's how to diagnose and fix it:

### Step 1: Check Flutter Console

Look at the Flutter console output. You should now see detailed error messages like:
```
Firebase Auth Error Code: operation-not-allowed
Firebase Auth Error Message: ...
```

The error code will tell you exactly what's wrong.

### Step 2: Common Causes & Solutions

#### Error: `operation-not-allowed`
**Cause:** Email/Password authentication is not enabled in Firebase Console

**Solution:**
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project
3. Go to **Authentication** → **Sign-in method**
4. Click on **Email/Password**
5. Toggle **Enable** to ON
6. Click **Save**

#### Error: `network-request-failed`
**Cause:** No internet connection or Firebase can't be reached

**Solution:**
- Check your internet connection
- Try again after a few seconds
- Check if Firebase services are down: https://status.firebase.google.com/

#### Error: `permission-denied` (Firestore)
**Cause:** Firestore security rules are blocking the request

**Solution:**
1. Go to Firebase Console → **Firestore Database** → **Rules**
2. For development/testing, use these rules:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Allow all reads and writes for authenticated users (TEST MODE)
    match /{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

3. Click **Publish**

**For Production**, use these more secure rules:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
      allow create: if request.auth != null && request.resource.data.uid == request.auth.uid;
    }
    
    match /workouts/{workoutId} {
      allow read, write: if request.auth != null && resource.data.userId == request.auth.uid;
      allow create: if request.auth != null && request.resource.data.userId == request.auth.uid;
    }
    
    match /exercises/{exerciseId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null;
    }
  }
}
```

#### Error: `email-already-in-use`
**Cause:** An account with this email already exists

**Solution:**
- Use the **Sign In** option instead
- Or use a different email address
- Or use **Forgot Password** to reset the password

#### Error: `weak-password`
**Cause:** Password is less than 6 characters

**Solution:**
- Use a password with at least 6 characters

#### Error: `invalid-email`
**Cause:** Email format is incorrect

**Solution:**
- Check the email format (must contain @)
- Remove any spaces

### Step 3: Verify Firebase Configuration

#### Check `google-services.json`

1. Make sure the file exists at: `android/app/google-services.json`
2. File size should be > 500 bytes (not empty)
3. Open it and verify it contains your Firebase project details

#### Check Firebase Services are Enabled

1. **Authentication:**
   - Go to Firebase Console → Authentication
   - Should show "Get started" or list of users
   - Email/Password should be enabled

2. **Firestore:**
   - Go to Firebase Console → Firestore Database
   - Should show database (not "Get started")
   - Check Rules tab - should allow authenticated users

### Step 4: Test with Simple Account

Try creating a test account:
- Email: `test@test.com`
- Password: `test123`
- Name: `Test User`

Watch the console for error messages.

### Step 5: Check App Logs

Run the app with verbose logging:
```bash
flutter run --verbose
```

Look for these log messages:
- `Firebase Auth Error Code: ...`
- `Firebase Auth Error Message: ...`
- `Error creating user in Firestore: ...`
- `Firestore error during signup: ...`

### Step 6: Verify Internet Connection

Make sure your device/emulator has internet access:
```bash
# On Android device
adb shell ping google.com

# Should show ping responses
```

## Still Having Issues?

### Clear App Data and Rebuild

```bash
# Stop the app
flutter clean

# Clear cache
flutter pub cache repair

# Get dependencies
flutter pub get

# Rebuild
flutter run
```

### Check Firebase Project Settings

1. Go to Firebase Console
2. Click gear icon → Project settings
3. Verify:
   - Project ID matches your `google-services.json`
   - Android package name: `com.example.gym_app`
   - SHA-1 certificate is added (optional for email/password)

### Enable Debug Logging

In `main.dart`, add this before `Firebase.initializeApp()`:

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Enable Firebase debug logging
  await FirebaseAuth.instance.setSettings(
    appVerificationDisabledForTesting: false,
  );
  
  await Firebase.initializeApp();
  runApp(const MyApp());
}
```

## Common Error Messages Explained

| Error Message | Meaning | Solution |
|--------------|---------|----------|
| "An authentication error occurred" | Generic Firebase Auth error | Check console for specific error code |
| "Failed to create user profile" | Firestore write failed | Check Firestore rules and internet |
| "No user found with this email" | Email doesn't exist in Firebase Auth | Sign up first |
| "Wrong password provided" | Incorrect password | Check password or use Forgot Password |
| "An account already exists" | Email already registered | Use Sign In instead |

## Need More Help?

1. Check the Flutter console output
2. Check Firebase Console → Authentication → Users
3. Check Firebase Console → Firestore Database → Data
4. Look at the error code in the message
5. Search for the specific error code in Firebase documentation

## Quick Checklist

- [ ] Firebase project created
- [ ] `google-services.json` in `android/app/`
- [ ] Email/Password authentication enabled in Firebase Console
- [ ] Firestore database created
- [ ] Firestore rules allow authenticated users
- [ ] Internet connection working
- [ ] App rebuilt after adding Firebase files
- [ ] No error in Flutter console during `Firebase.initializeApp()`

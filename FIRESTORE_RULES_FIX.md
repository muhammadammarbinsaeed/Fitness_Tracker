# Fix Firestore Permission Errors

## The Problem

You're seeing "error occurred during sign up/sign in" because **Firestore is blocking the write operation**.

## Why This Happens

When you create a Firebase project and enable Firestore in "test mode", the rules expire after 30 days. Or if you started in "production mode", writes are blocked by default.

## The Solution

### Step 1: Go to Firebase Console

1. Open https://console.firebase.google.com/
2. Select your project
3. Click **Firestore Database** in the left menu
4. Click the **Rules** tab

### Step 2: Update the Rules

**For Development/Testing**, use these rules (allows all authenticated users):

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Allow read/write for all authenticated users
    match /{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

**For Production**, use these more secure rules:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can only read/write their own user document
    match /users/{userId} {
      allow read: if request.auth != null && request.auth.uid == userId;
      allow write: if request.auth != null && request.auth.uid == userId;
      allow create: if request.auth != null && request.resource.data.uid == request.auth.uid;
    }
    
    // Users can only read/write their own workouts
    match /workouts/{workoutId} {
      allow read: if request.auth != null && resource.data.userId == request.auth.uid;
      allow write: if request.auth != null && resource.data.userId == request.auth.uid;
      allow create: if request.auth != null && request.resource.data.userId == request.auth.uid;
    }
    
    // All authenticated users can read exercises
    // Only authenticated users can write (you can restrict this to admin only later)
    match /exercises/{exerciseId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null;
    }
  }
}
```

### Step 3: Publish the Rules

1. After pasting the rules, click **Publish**
2. Wait for confirmation message

### Step 4: Test Again

1. Stop your app
2. Run: `flutter run`
3. Try signing up with a new email
4. Should work without errors now!

## How to Verify It's Working

### Check Firebase Console

After signing up:

1. Go to **Firestore Database** → **Data** tab
2. You should see a `users` collection
3. Click on it to see user documents
4. Each document ID should match the user's UID from Authentication

### Check Flutter Console

You should see:
```
D/FirebaseAuth: Notifying id token listeners about user ( <user-id> )
```

And NO errors like:
```
Error creating user in Firestore: ...
Failed to create user profile: ...
```

## Common Rule Errors

### Error: `PERMISSION_DENIED`
**Cause:** Rules don't allow the operation

**Fix:** Use the test mode rules above

### Error: `Rules expired`
**Cause:** Test mode rules expired after 30 days

**Fix:** Update rules as shown above

### Error: `Missing or insufficient permissions`
**Cause:** User is not authenticated or rules are too restrictive

**Fix:** 
1. Make sure user is logged in
2. Use test mode rules
3. Check that `request.auth != null` in rules

## Why Your Current Setup Fails

1. **Sign Up:**
   - Firebase Auth creates user ✅
   - App tries to write to Firestore ❌ (permission denied)
   - Error shown but user exists in Auth

2. **Sign In:**
   - Firebase Auth succeeds ✅
   - App tries to read from Firestore ❌ (document doesn't exist OR permission denied)
   - Error shown

## After Fixing Rules

1. **Sign Up:**
   - Firebase Auth creates user ✅
   - App writes to Firestore ✅
   - Success! No error

2. **Sign In:**
   - Firebase Auth succeeds ✅
   - App reads from Firestore ✅ (or creates if missing)
   - Success! Navigates to home screen

## Quick Test

After updating rules, try this:

1. Delete the existing user from Firebase Console → Authentication
2. Sign up again with the same email
3. Should work without errors
4. Check Firestore → Data → users collection
5. You should see your user document

---

**Update the rules now and try again!** This should fix both signup and signin errors.

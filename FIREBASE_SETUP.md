# Firebase Setup Instructions

This project requires Firebase configuration to work properly. Follow these steps to set up Firebase for your Flutter app.

## 1. Create a Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project" or select an existing project
3. Follow the setup wizard to create your project

## 2. Register Your App

### For Android:
1. In Firebase Console, click the Android icon
2. Register app with package name: `com.example.remote_patient_monitoring`
3. Download `google-services.json`
4. Place it in `android/app/` directory

### For iOS:
1. In Firebase Console, click the iOS icon
2. Register app with bundle ID: `com.example.remotePatientMonitoring`
3. Download `GoogleService-Info.plist`
4. Place it in `ios/Runner/` directory

### For Web:
1. In Firebase Console, click the Web icon
2. Register your web app
3. Copy the Firebase configuration
4. Create `lib/firebase_options.dart` (see template below)

## 3. Enable Firebase Services

In your Firebase Console, enable these services:

1. **Authentication**
   - Go to Authentication → Sign-in method
   - Enable Email/Password authentication

2. **Cloud Firestore**
   - Go to Firestore Database
   - Create database in production mode
   - Set up security rules (see firestore_rules.txt)

3. **Firebase Cloud Messaging** (Optional, for notifications)
   - Already enabled by default

## 4. Install Firebase CLI

```bash
# Install Firebase CLI globally
npm install -g firebase-tools

# Login to Firebase
firebase login

# Initialize Firebase in your project
firebase init
```

## 5. Configure FlutterFire

```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Configure Firebase for your Flutter project
flutterfire configure
```

This will automatically create `lib/firebase_options.dart` with your Firebase configuration.

## 6. Firestore Security Rules

Copy the rules from `firestore_rules.txt` to your Firestore Security Rules in Firebase Console.

## 7. Create Demo Account (Optional)

To create the demo account mentioned in the login screen:
1. Use Firebase Console → Authentication
2. Add user manually:
   - Email: demo@patient.com
   - Password: demo123
3. Then create a patient document in Firestore with this user's UID

## Troubleshooting

### Common Issues:

1. **"Default FirebaseApp not initialized"**
   - Make sure `google-services.json` (Android) or `GoogleService-Info.plist` (iOS) is in the correct location
   - Run `flutterfire configure` again

2. **Build errors**
   - Run `flutter clean`
   - Run `flutter pub get`
   - Rebuild the app

3. **Firestore permission denied**
   - Check your Firestore security rules
   - Make sure user is authenticated before accessing Firestore

## Environment Variables

This app doesn't use environment variables for Firebase config. All configuration is handled through:
- `google-services.json` (Android)
- `GoogleService-Info.plist` (iOS)  
- `lib/firebase_options.dart` (All platforms)

## Next Steps

After Firebase setup:
1. Run the app: `flutter run`
2. Register a new account or use the demo account
3. Test the features: reminders, readings, gamification

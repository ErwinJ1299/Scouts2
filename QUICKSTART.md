# Quick Start Guide

## ⚡ Get Your App Running in 5 Steps

### Step 1: Install Dependencies
```bash
cd c:\FlutterProjects\Scouts
flutter pub get
```

### Step 2: Configure Firebase
```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Configure Firebase (this will create firebase_options.dart)
flutterfire configure
```

Follow the prompts to:
- Select or create a Firebase project
- Select platforms (Android, iOS, Web)
- The tool will automatically generate `lib/firebase_options.dart`

### Step 3: Enable Firebase Services

Go to [Firebase Console](https://console.firebase.google.com/):

1. **Enable Authentication**
   - Navigate to: Authentication → Sign-in method
   - Enable: Email/Password

2. **Create Firestore Database**
   - Navigate to: Firestore Database
   - Click: Create database
   - Select: Start in production mode
   - Choose a location

3. **Update Security Rules**
   - Copy rules from `firestore_rules.txt`
   - Paste in: Firestore Database → Rules
   - Publish the rules

### Step 4: Run the App
```bash
# Check available devices
flutter devices

# Run on connected device
flutter run

# Or run on specific device
flutter run -d chrome    # For web
flutter run -d emulator  # For Android emulator
```

### Step 5: Test the App

**Option 1: Create a new account**
- Click "Don't have an account? Register"
- Fill in your details
- Select role (Patient recommended for testing)
- Register and explore!

**Option 2: Use demo account** (if created)
- Email: demo@patient.com
- Password: demo123

## 🎯 What to Try

1. **Dashboard Tab**
   - View welcome card with points and streak
   - Mark tasks as complete to earn points
   - Check latest health readings

2. **Reminders Tab**
   - View all your reminders
   - Toggle reminders on/off

3. **Progress Tab**
   - See your total points and current streak
   - View earned badges
   - Check which badges are still available

## 🔧 Troubleshooting

### Issue: "Default FirebaseApp not initialized"
**Solution:**
```bash
# Re-run FlutterFire configuration
flutterfire configure

# Clean and rebuild
flutter clean
flutter pub get
flutter run
```

### Issue: "Permission denied" when accessing Firestore
**Solution:**
- Make sure you're logged in
- Check that Firestore rules are properly set (see firestore_rules.txt)
- Verify authentication is enabled in Firebase Console

### Issue: Build fails on Android
**Solution:**
```bash
# Make sure google-services.json exists
# Location: android/app/google-services.json

# If missing, download from Firebase Console:
# Project Settings → Your Android App → Download google-services.json

# Then rebuild
flutter clean
flutter run
```

### Issue: Packages not found
**Solution:**
```bash
# Clear pub cache and reinstall
flutter pub cache clean
flutter pub get
```

## 📱 Creating Demo Data

To fully test the app, you'll want some data. Here's how to create it:

### Method 1: Using the App
1. Register an account
2. Complete some tasks to earn points
3. Reminders will show on the dashboard

### Method 2: Using Firebase Console
1. Go to Firestore Database
2. Create documents manually:

**Create a Reminder:**
```
Collection: reminders
Document ID: auto-generated
Fields:
  - id: (same as document ID)
  - patientId: (your user UID)
  - type: "medicine"
  - label: "Take Metformin"
  - time: "08:00"
  - daysOfWeek: [0,1,2,3,4,5,6]
  - isActive: true
  - createdAt: (current timestamp)
```

**Create a Reading:**
```
Collection: readings
Document ID: auto-generated
Fields:
  - id: (same as document ID)
  - patientId: (your user UID)
  - glucose: 120
  - bpSystolic: 120
  - bpDiastolic: 80
  - steps: 5000
  - timestamp: (current timestamp)
  - source: "manual"
```

## 🚀 Next Steps

After getting the basic app running:

1. **Customize the theme** in `lib/main.dart`
2. **Add more reminders** through Firestore Console
3. **Test gamification** by completing tasks
4. **Implement IoT simulator** (see README.md)
5. **Add charts** using fl_chart package
6. **Implement notifications** using flutter_local_notifications

## 📚 More Documentation

- `README.md` - Full project requirements and goals
- `FIREBASE_SETUP.md` - Detailed Firebase configuration
- `PROJECT_STRUCTURE.md` - Code architecture and features
- `firestore_rules.txt` - Security rules for Firestore

## 💡 Tips

1. **Use Flutter DevTools** for debugging
   ```bash
   flutter run --observatory-port=9999
   ```

2. **Hot Reload** is your friend - make changes and see them instantly
   - Press `r` in terminal for hot reload
   - Press `R` for hot restart

3. **Check logs** for detailed error messages
   ```bash
   flutter logs
   ```

4. **Format your code** before committing
   ```bash
   flutter format .
   ```

Happy coding! 🎉

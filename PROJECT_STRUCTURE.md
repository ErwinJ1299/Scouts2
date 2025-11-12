# Remote Patient Monitoring Compliance Coach - Project Structure

## 📁 Project Overview

This Flutter application helps chronic patients stay compliant with their treatment through smart reminders, gamified health tracking, and progress monitoring.

## 🏗️ Architecture

```
lib/
├── main.dart                 # App entry point, Firebase initialization
├── firebase_options.dart     # Firebase configuration (generated)
├── models/                   # Data models
│   ├── patient.dart          # Patient profile model
│   ├── reminder.dart         # Reminder/task model
│   ├── reading.dart          # Health readings model
│   └── gamification_progress.dart  # Gamification & badges
├── services/                 # Business logic layer
│   ├── auth_service.dart     # Firebase Authentication
│   └── firestore_service.dart # Firestore CRUD operations
├── screens/                  # UI screens
│   ├── login_screen.dart     # Login/Registration
│   └── patient_dashboard_screen.dart  # Main dashboard
├── widgets/                  # Reusable UI components
└── utils/                    # Helper functions
```

## 🎯 Features Implemented

### ✅ Authentication
- Email/password login
- User registration with role selection (patient/doctor)
- Automatic profile creation
- Session management

### ✅ Patient Dashboard
- **Dashboard Tab**: Today's tasks, latest health readings, quick actions
- **Reminders Tab**: View all reminders, toggle active/inactive
- **Progress Tab**: Points, streaks, earned badges, available badges

### ✅ Gamification System
- Points awarded for completed tasks (10-20 points per task)
- Streak tracking (consecutive days)
- Badge system with 4 badges:
  - 🌟 First Step (10 points)
  - 🔥 Week Warrior (70 points, 7-day streak)
  - 🏆 Health Champion (100 points)
  - 👑 Consistency King (300 points, 30-day streak)

### ✅ Data Models
- **Patient**: Profile, conditions, points, streak
- **Reminder**: Medicine/exercise/checkup tasks with scheduling
- **Reading**: Glucose, blood pressure, steps, heart rate
- **GamificationProgress**: Points, streaks, badges tracking

### ✅ Firebase Integration
- Firebase Authentication
- Cloud Firestore for data storage
- Real-time data streaming
- Secure Firestore security rules

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.0.0 or higher)
- Firebase project
- Android Studio / Xcode (for mobile development)

### Installation

1. **Clone the repository**
   ```bash
   cd c:\FlutterProjects\Scouts
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Setup Firebase**
   - Follow instructions in `FIREBASE_SETUP.md`
   - Run `flutterfire configure`
   - Place `google-services.json` in `android/app/`

4. **Run the app**
   ```bash
   flutter run
   ```

## 📱 Usage

### Demo Account
- Email: demo@patient.com
- Password: demo123

### Creating a New Account
1. Open the app
2. Click "Don't have an account? Register"
3. Enter name, email, password
4. Select role (Patient or Doctor)
5. Click "Register"

### Using the Dashboard
1. **Dashboard Tab**: View today's tasks and mark them as complete
2. **Reminders Tab**: Manage your reminders
3. **Progress Tab**: Check your points, streaks, and badges

## 🔧 Configuration

### Firebase Collections

**patients/**
- User profiles with points and streaks

**reminders/**
- Task reminders with scheduling

**readings/**
- Health metrics data

**gamification/**
- Progress tracking and badges

### Security Rules
See `firestore_rules.txt` for Firestore security configuration.

## 🎨 UI/UX Design

- **Theme**: Material 3 with teal primary color
- **Design**: Clean, card-based layout
- **Accessibility**: Large touch targets, clear typography
- **Navigation**: Bottom navigation bar with 3 tabs

## 📊 Data Flow

1. User logs in → AuthService validates credentials
2. Dashboard loads → FirestoreService streams patient data
3. User marks task complete → Points awarded, streak updated
4. Badge system checks → Auto-awards earned badges
5. Real-time updates → UI reflects changes instantly

## 🔐 Security

- Firebase Authentication for user management
- Firestore security rules restrict data access
- Users can only read/write their own data
- No sensitive data in client code

## 🚧 Future Enhancements

### Planned Features
1. **IoT Simulator**: Node.js script to generate mock health data
2. **Charts & Graphs**: Visualize health trends using fl_chart
3. **Local Notifications**: Smart reminders using flutter_local_notifications
4. **Doctor Dashboard**: View assigned patients and adherence scores
5. **ABDM Integration**: Mock API for health data sharing
6. **AI Predictions**: Adherence predictor using ML
7. **Add/Edit Reminders**: Full CRUD interface for reminders
8. **Health Data Entry**: Manual input for readings
9. **Export Reports**: PDF/CSV export for doctors

## 🐛 Known Issues

1. Firebase configuration must be completed before running
2. Add reminder feature is placeholder (coming soon)
3. Charts not yet implemented (fl_chart dependency added)
4. Notification scheduling not implemented

## 📝 Development Notes

### Adding New Features

**To add a new model:**
1. Create file in `lib/models/`
2. Add `toJson()` and `fromJson()` methods
3. Implement `copyWith()` for immutability

**To add a new service:**
1. Create file in `lib/services/`
2. Add to providers in `main.dart`
3. Use Provider to access in widgets

**To add a new screen:**
1. Create file in `lib/screens/`
2. Add route in `main.dart`
3. Navigate using `Navigator.pushNamed()`

### Testing

```bash
# Run tests (once implemented)
flutter test

# Generate coverage
flutter test --coverage

# Run on specific device
flutter run -d <device-id>
```

## 📄 License

This project is built for the SciTech Innovation Hackathon 2025.

## 👥 Contributors

Generated by GitHub Copilot for hackathon demonstration.

## 📞 Support

For issues or questions:
1. Check `FIREBASE_SETUP.md` for Firebase configuration
2. Review Firestore security rules in `firestore_rules.txt`
3. Ensure all dependencies are installed: `flutter pub get`

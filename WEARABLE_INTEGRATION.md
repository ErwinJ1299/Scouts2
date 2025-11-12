# Wearable Integration Guide

## Overview
The app now integrates with **Google Fit** (Android) and **Apple HealthKit** (iOS) to automatically sync health data from wearable devices like smartwatches and fitness trackers.

## Supported Wearable Devices

### Android (via Google Fit)
- **Smartwatches:** Wear OS devices (Samsung Galaxy Watch, Pixel Watch, etc.)
- **Fitness Trackers:** Fitbit (synced to Google Fit), Mi Band, etc.
- **Other Apps:** Any app that syncs data to Google Fit

### iOS (via HealthKit)
- **Apple Watch:** All models
- **Fitness Trackers:** Fitbit (synced to Health app), etc.
- **Other Apps:** Any app that syncs data to Apple Health

## Supported Health Metrics

The app can sync the following data types from wearables:

| Metric | Unit | Source |
|--------|------|--------|
| **Steps** | count | Activity trackers, smartwatches |
| **Heart Rate** | bpm | Smartwatches with HR sensors |
| **Blood Glucose** | mg/dL | Continuous glucose monitors (CGM) |
| **Blood Pressure** | mmHg | Smart BP monitors |
| **Weight** | kg | Smart scales |
| **Active Calories** | kcal | Activity trackers |
| **Distance** | meters | GPS-enabled devices |
| **Sleep** | hours | Smartwatches, sleep trackers |

## How to Use

### 1. Connect Your Wearable

#### For Android Users:
1. Install **Google Fit** app from Play Store
2. Open Google Fit and sign in with your Google account
3. Connect your wearable device to Google Fit:
   - For Wear OS watches: They auto-connect
   - For Fitbit: Install Fitbit app and enable Google Fit sync
   - For other devices: Follow device-specific instructions

#### For iOS Users:
1. Apple Health app comes pre-installed
2. Connect your wearable device:
   - For Apple Watch: Pair via Watch app
   - For Fitbit: Install Fitbit app and enable Health app sync
   - For other devices: Follow device-specific instructions

### 2. Enable Sync in App

1. Open the Patient Monitoring Coach app
2. Tap the **Watch icon** (⌚) in the top-right corner
3. Tap **"Connect Wearable"** button
4. Grant the requested permissions:
   - ✅ Read steps
   - ✅ Read heart rate
   - ✅ Read blood glucose
   - ✅ Read blood pressure
   - ✅ Read weight
   - ✅ Read activity data

### 3. Sync Your Data

#### Manual Sync:
1. Go to the Wearable Sync screen (tap watch icon)
2. Tap **"Sync Now"** button
3. Wait for sync to complete (usually takes 2-5 seconds)
4. View synced data on the dashboard

#### Automatic Sync:
- Data syncs automatically every hour (when app is open)
- Background sync will be implemented in future updates

## Privacy & Security

### Data Storage
- All health data is encrypted and stored in Firebase Firestore
- Data is associated with your user account only
- No data is shared with third parties

### Permissions
- The app only requests necessary permissions
- You can revoke permissions anytime in device settings
- The app works even if you don't connect wearables (manual entry still available)

### HIPAA Compliance
- All data transmission uses HTTPS/TLS encryption
- Firebase Firestore is HIPAA-compliant when configured properly
- We follow healthcare data security best practices

## Troubleshooting

### "Health data access denied"
**Solution:** 
1. Go to device Settings
2. Find "Patient Monitoring Coach" app
3. Grant health permissions manually

**Android:**
- Settings → Apps → Patient Monitoring Coach → Permissions → Physical activity

**iOS:**
- Settings → Health → Data Access & Devices → Patient Monitoring Coach → Turn on all

### "No health data available"
**Causes:**
- Wearable not connected to Google Fit / Health app
- No recent activity recorded
- Permissions not granted

**Solution:**
1. Open Google Fit / Health app
2. Verify your wearable is connected
3. Check if data is showing up there first
4. Try syncing again in our app

### "Sync failed"
**Solution:**
1. Check internet connection
2. Make sure you're logged in
3. Try disconnecting and reconnecting wearable
4. Restart the app

## Data Accuracy

### Important Notes
- **Wearable accuracy varies by device:** Medical-grade devices are more accurate than consumer fitness trackers
- **Heart rate:** Generally accurate for resting HR, less so during exercise
- **Blood glucose:** Requires specialized CGM devices (not all smartwatches support this)
- **Blood pressure:** Requires specialized BP monitors with smartwatch integration
- **Steps:** Generally accurate within 5-10%

### Medical Use Disclaimer
⚠️ **This app is for health monitoring and coaching, not medical diagnosis. Always consult healthcare professionals for medical decisions.**

## Recommended Wearables

### Best for Comprehensive Health Tracking
1. **Apple Watch Series 9/Ultra** (iOS)
   - Heart rate, ECG, blood oxygen, temperature
   - Fall detection, sleep tracking
   - Premium integration with Health app

2. **Samsung Galaxy Watch 6** (Android)
   - Heart rate, ECG, blood oxygen, body composition
   - Sleep tracking, stress monitoring
   - Good Google Fit integration

3. **Fitbit Sense 2** (Both platforms)
   - Heart rate, ECG, SpO2, stress
   - Excellent sleep tracking
   - Syncs to Google Fit & Apple Health

### Best Budget Options
1. **Mi Band 8** - Basic fitness tracking
2. **Amazfit GTS 4** - Comprehensive at mid-price
3. **Samsung Galaxy Fit 3** - Good Android integration

### For Medical-Grade Accuracy
1. **Dexcom G7** - Continuous glucose monitoring
2. **Withings BPM Connect** - Clinical-grade BP monitor
3. **Withings Body+** - Smart scale with body composition

## Developer Notes

### Architecture
```
Wearable Device → Google Fit/HealthKit → health package → HealthService → Firestore → Dashboard UI
```

### Files
- `lib/services/health_service.dart` - Core wearable integration logic
- `lib/screens/wearable_sync_screen.dart` - UI for sync management
- `lib/models/reading.dart` - Data model with `source` field

### Permissions (AndroidManifest.xml)
```xml
<uses-permission android:name="android.permission.ACTIVITY_RECOGNITION"/>
<uses-permission android:name="android.permission.BODY_SENSORS"/>
<uses-permission android:name="android.permission.health.READ_HEART_RATE"/>
<uses-permission android:name="android.permission.health.READ_STEPS"/>
<!-- + more health permissions -->
```

### Future Enhancements
- [ ] Background sync with WorkManager
- [ ] Real-time sync notifications
- [ ] Weekly health reports
- [ ] Anomaly detection (e.g., irregular heartbeat alerts)
- [ ] Export data to CSV/PDF
- [ ] Integration with more health platforms (Strava, MyFitnessPal, etc.)

## Testing

### Without Real Wearable
1. Use Google Fit app to manually add health data
2. Sync in our app
3. Verify data appears in dashboard

### With Real Wearable
1. Wear device for a day
2. Ensure it syncs to Google Fit / Health app
3. Open our app and sync
4. Compare data accuracy with source app

## Support

For issues with wearable integration:
1. Check this guide first
2. Verify wearable is working in Google Fit / Health app
3. Try manual sync multiple times
4. Contact support with:
   - Device model
   - Android/iOS version
   - Screenshots of error messages
   - Steps you've already tried

---

**Last Updated:** December 2024  
**App Version:** 1.0.0  
**Supported Platforms:** Android 5.0+, iOS 13.0+

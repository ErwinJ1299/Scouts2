# Google Fit Setup for Wearable Integration

## Prerequisites
- Android device running Android 5.0 (Lollipop) or higher
- Google account
- Wearable device (smartwatch, fitness tracker, etc.)

## Step 1: Install Google Fit

1. Open **Google Play Store**
2. Search for "**Google Fit**"
3. Tap **Install**
4. Wait for installation to complete

## Step 2: Set Up Google Fit

1. Open **Google Fit** app
2. Sign in with your **Google account**
3. Grant necessary permissions:
   - ✅ Physical activity
   - ✅ Location (for distance tracking)
   - ✅ Body sensors (for heart rate)
4. Set up your profile:
   - Enter height, weight, age, gender
   - Set fitness goals (optional)

## Step 3: Connect Your Wearable

### For Wear OS Watches (Samsung Galaxy Watch, Pixel Watch, etc.)

1. Install **Wear OS** app from Play Store
2. Open Wear OS app on your phone
3. Tap **"Set up a watch"**
4. Follow pairing instructions
5. Your watch will automatically sync to Google Fit

### For Fitbit Devices

1. Install **Fitbit** app from Play Store
2. Set up your Fitbit device in the Fitbit app
3. In Fitbit app, go to:
   - Account icon → Advanced Settings → Google Fit
   - Tap **"Connect"**
   - Grant permissions
4. Your Fitbit data will now sync to Google Fit

### For Mi Band / Amazfit

1. Install **Zepp Life** (formerly Mi Fit) or **Zepp** app
2. Pair your device
3. In the app:
   - Profile → Settings → Third-party access → Google Fit
   - Enable Google Fit sync
   - Grant permissions

### For Samsung Galaxy Watches (non-Wear OS)

1. Install **Samsung Health** app
2. Pair your Galaxy Watch
3. In Samsung Health:
   - Menu → Settings → Connected services → Google Fit
   - Tap **"Connect"**
   - Grant permissions

## Step 4: Verify Data in Google Fit

1. Open Google Fit app
2. Check if data is showing:
   - Steps on home screen
   - Heart rate (tap Journal → Heart points)
   - Weight (tap Journal → Weight)
3. If no data, wait 5-10 minutes for initial sync

## Step 5: Connect to Patient Monitoring Coach

1. Open **Patient Monitoring Coach** app
2. Log in to your account
3. Tap the **Watch icon** (⌚) in top-right corner
4. Tap **"Connect Wearable"** button
5. Grant health permissions when prompted
6. Tap **"Sync Now"** to sync your first data

## Verification

### Check if Sync is Working:

1. Record some activity (walk 100 steps)
2. Wait 2-3 minutes for sync to Google Fit
3. Open Patient Monitoring Coach
4. Go to Wearable Sync screen
5. Tap "Sync Now"
6. Verify steps appear in the dashboard

## Troubleshooting

### "No device connected"
- Make sure your wearable is paired and showing in Google Fit
- Restart your wearable device
- Restart Google Fit app

### "Data not syncing to Google Fit"
- Check if wearable companion app (Zepp, Fitbit, Samsung Health) is open
- Force sync in companion app
- Check if Google Fit permissions are granted in companion app

### "Permission denied in Patient Monitoring Coach"
1. Go to Android Settings
2. Apps → Patient Monitoring Coach → Permissions
3. Enable "Physical activity" permission
4. Open app and try connecting again

### "Old data showing"
- Wearable might not have synced recently
- Open Google Fit to trigger sync
- Wait 2-3 minutes, then sync in our app

## Data Sync Frequency

| Source | Sync to Google Fit | Our App Sync |
|--------|-------------------|--------------|
| Wear OS Watch | Real-time | On-demand / Hourly |
| Fitbit | Every 15 minutes | On-demand / Hourly |
| Mi Band | When app is open | On-demand / Hourly |
| Samsung Watch | Every 1 hour | On-demand / Hourly |

## Privacy Settings

### Control What Data is Shared

1. Open Google Fit
2. Profile → Settings → Manage connected apps
3. Find Patient Monitoring Coach
4. Toggle individual data types on/off

### Disconnect Our App

1. Google Fit → Profile → Settings → Manage connected apps
2. Find Patient Monitoring Coach
3. Tap "Disconnect"

## Best Practices

1. **Keep Google Fit running in background**
   - Don't force-close Google Fit
   - Disable battery optimization for Google Fit

2. **Wear your device consistently**
   - Wear watch on same wrist
   - Ensure good fit (not too loose)

3. **Manual data entry**
   - If wearable doesn't support a metric (e.g., blood glucose)
   - Enter manually in Google Fit or our app

4. **Regular syncing**
   - Open our app daily
   - Tap "Sync Now" to get latest data

## Advanced: Multiple Devices

If you have multiple wearables:

1. Connect all to Google Fit
2. Google Fit will automatically aggregate data
3. Our app will pull the aggregated data
4. No duplicate entries (Google Fit handles deduplication)

## Next Steps

- ✅ Set up Google Fit
- ✅ Connect your wearable
- ✅ Sync to Patient Monitoring Coach
- 📋 Explore dashboard metrics
- 🏆 Earn points and badges for healthy habits
- 💊 Set up medication reminders
- 📊 Track your health trends

## Need Help?

### Google Fit Issues
- Google Fit Help Center: https://support.google.com/fit
- Check if Google Fit is down: https://downdetector.com/status/google-fit

### Our App Issues
- Re-read WEARABLE_INTEGRATION.md
- Check permissions in Android Settings
- Try logging out and back in
- Contact support with device details

---

**Note:** Screenshots and device-specific instructions may vary based on Android version and device manufacturer.

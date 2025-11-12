# Wearable Integration - Quick Test Checklist

## 🧪 Testing Wearable Integration

### Prerequisites
- ✅ App successfully built and running on device
- ✅ Google Fit app installed on test device
- ⬜ Wearable device paired (or test data in Google Fit)

---

## Test 1: Permission Flow

**Steps:**
1. Open Patient Monitoring Coach app
2. Tap watch icon (⌚) in top-right corner
3. Should see "Not Connected" status
4. Tap "Connect Wearable" button
5. Permission dialog should appear

**Expected Result:**
- ✅ Permission dialog lists health data types
- ✅ After granting, status changes to "Connected"
- ✅ "Sync Now" button appears

**If fails:**
- Check if app has health permissions in Settings → Apps → Patient Monitoring Coach

---

## Test 2: Manual Sync

**Steps:**
1. Open Google Fit app
2. Add test data manually:
   - Tap Journal → Steps
   - Add 5000 steps for today
3. Go back to Patient Monitoring Coach
4. Tap "Sync Now" button
5. Wait 2-5 seconds

**Expected Result:**
- ✅ Loading spinner appears
- ✅ "Health data synced successfully!" message
- ✅ Latest data preview shows 5000 steps
- ✅ "Last synced: Just now" appears

**If fails:**
- Check internet connection
- Verify data is in Google Fit
- Try syncing again after 30 seconds

---

## Test 3: Dashboard Display

**Steps:**
1. After successful sync, go back to dashboard
2. Check "Today's Health Metrics" section
3. Look for steps reading

**Expected Result:**
- ✅ Steps showing as 5000
- ✅ Source indicator shows "wearable" or sync icon
- ✅ Timestamp is today

**If fails:**
- Refresh dashboard (pull down)
- Check Firestore console for new reading document

---

## Test 4: Real Wearable Data

**If you have a smartwatch/fitness tracker:**

1. Wear device and walk 100 steps
2. Wait 2-3 minutes for sync to Google Fit
3. Open Google Fit, verify steps updated
4. Open our app → Wearable Sync
5. Tap "Sync Now"
6. Check dashboard

**Expected Result:**
- ✅ Real-time step count from wearable
- ✅ Heart rate (if watch has HR sensor)
- ✅ Multiple metrics synced simultaneously

---

## Test 5: Multiple Metrics

**Steps:**
1. In Google Fit, add various test data:
   - Steps: 5000
   - Weight: 70 kg
   - Heart rate: 72 bpm
2. Sync in our app
3. Check data preview

**Expected Result:**
- ✅ All 3 metrics show in preview grid
- ✅ Each has correct icon and unit
- ✅ Values match Google Fit

---

## Test 6: Error Handling

**Test 6a: No Internet**
1. Turn off WiFi and mobile data
2. Try to sync
3. Should show error message

**Test 6b: No Data**
1. Clear all data from Google Fit
2. Try to sync
3. Should handle gracefully

**Test 6c: Permission Revoked**
1. Go to Settings → Apps → Patient Monitoring Coach
2. Revoke health permissions
3. Try to sync
4. Should prompt to re-grant

---

## Test 7: Gamification Integration

**Steps:**
1. Sync wearable data
2. Check Progress tab
3. Verify points awarded

**Expected Result:**
- ✅ Points increase after sync
- ✅ Streaks may update
- ✅ Badges may be awarded

---

## Test 8: Data Source Tracking

**Steps:**
1. Manually add a reading (glucose: 120)
2. Sync wearable data (steps: 3000)
3. Check dashboard or Firestore

**Expected Result:**
- ✅ Manual glucose has source: "manual"
- ✅ Wearable steps has source: "wearable"
- ✅ Both show in timeline correctly

---

## Test 9: Historical Data

**Steps:**
1. Add data to Google Fit for yesterday
2. Sync in our app
3. Check if historical data is fetched

**Current Status:**
- ⚠️ Only fetches TODAY's data (by design)
- 🔄 Historical sync feature coming in future update

---

## Test 10: UI/UX Flow

**Steps:**
1. Use app as a new user would
2. Follow natural flow:
   - Login → Dashboard → See watch icon
   - Tap watch icon → Clear instructions
   - Connect wearable → Easy permission flow
   - Sync → Immediate feedback
   - View data → Clear presentation

**Expected Result:**
- ✅ Intuitive navigation
- ✅ Clear labels and icons
- ✅ Helpful error messages
- ✅ "How it works" section is educational

---

## 📊 Test Results Template

```
Date: _______________
Tester: ____________
Device: ____________ (e.g., Motorola edge 50 fusion)
Android Version: ____
Wearable: ___________ (or "Test data")

| Test # | Test Name | Pass/Fail | Notes |
|--------|-----------|-----------|-------|
| 1 | Permission Flow | ⬜ | |
| 2 | Manual Sync | ⬜ | |
| 3 | Dashboard Display | ⬜ | |
| 4 | Real Wearable | ⬜ | N/A if no wearable |
| 5 | Multiple Metrics | ⬜ | |
| 6a | No Internet Error | ⬜ | |
| 6b | No Data Error | ⬜ | |
| 6c | Permission Revoked | ⬜ | |
| 7 | Gamification | ⬜ | |
| 8 | Data Source | ⬜ | |
| 9 | Historical Data | ⬜ | Expected: N/A |
| 10 | UI/UX Flow | ⬜ | |

Overall: ⬜ PASS / ⬜ FAIL

Critical Issues:
-

Minor Issues:
-

Suggestions:
-
```

---

## 🚨 Common Issues & Fixes

### "Permission denied"
**Fix:** Settings → Apps → Patient Monitoring Coach → Permissions → Physical activity → Allow

### "No data available"
**Fix:** Add test data in Google Fit first, wait 30 sec, try again

### "Sync failed"
**Fix:** Check internet, restart app, try again

### Data not showing in dashboard
**Fix:** Pull down to refresh, or restart app

### Watch icon not visible
**Fix:** Make sure you're logged in as patient (not doctor)

---

## ✅ Success Criteria

**Minimum for MVP:**
- ✅ Can connect wearable (grant permissions)
- ✅ Can sync data manually
- ✅ Data appears in dashboard
- ✅ No app crashes

**Nice to have:**
- ✅ Multiple metrics sync correctly
- ✅ Error messages are helpful
- ✅ UI is intuitive
- ✅ Performance is smooth (< 5 sec sync)

---

## 📸 Screenshots to Capture

For documentation:
1. Wearable Sync screen (Not Connected state)
2. Permission dialog
3. Wearable Sync screen (Connected state)
4. Latest data preview grid
5. Dashboard with wearable data
6. Watch icon in AppBar

---

## 🔄 Next Steps After Testing

If all tests pass:
1. ✅ Mark Priority 1 as COMPLETE
2. 🎉 Celebrate! Wearable integration is LIVE
3. 📝 Document any issues found
4. 🚀 Move to Priority 2: Enhanced Dashboard Charts

If issues found:
1. 🐛 Log issues with severity (Critical / Major / Minor)
2. 🔧 Fix critical issues before moving forward
3. 📋 Add minor issues to backlog
4. 🔄 Re-test after fixes

---

**Good luck with testing! 🧪✨**

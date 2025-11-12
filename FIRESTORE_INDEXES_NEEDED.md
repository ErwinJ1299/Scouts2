# Firestore Index Setup Required ⚠️

## Issue
The app is working but showing these warnings:

```
The query requires an index. You can create it here:
```

## Required Indexes

### 1. Readings Collection
**Query**: `readings where patientId == userId order by timestamp DESC`

**Index to Create**:
- Collection: `readings`
- Fields:
  - `patientId` (Ascending)
  - `timestamp` (Descending)

**Quick Link**: 
```
https://console.firebase.google.com/v1/r/project/scouts-health-monitor-2025/firestore/indexes?create_composite=Cltwcm9qZWN0cy9zY291dHMtaGVhbHRoLW1vbml0b3ItMjAyNS9kYXRhYmFzZXMvKGRlZmF1bHQpL2NvbGxlY3Rpb25Hcm91cHMvcmVhZGluZ3MvaW5kZXhlcy9fEAEaDQoJcGF0aWVudElkEAEaDQoJdGltZXN0YW1wEAIaDAoIX19uYW1lX18QAg
```

### 2. Reminders Collection  
**Query**: `reminders where patientId == userId order by time ASC`

**Index to Create**:
- Collection: `reminders`
- Fields:
  - `patientId` (Ascending)
  - `time` (Ascending)

**Quick Link**:
```
https://console.firebase.google.com/v1/r/project/scouts-health-monitor-2025/firestore/indexes?create_composite=Clxwcm9qZWN0cy9zY291dHMtaGVhbHRoLW1vbml0b3ItMjAyNS9kYXRhYmFzZXMvKGRlZmF1bHQpL2NvbGxlY3Rpb25Hcm91cHMvcmVtaW5kZXJzL2luZGV4ZXMvXxABGg0KCXBhdGllbnRJZBABGggKBHRpbWUQARoMCghfX25hbWVfXxAB
```

## How to Create Indexes

### Option 1: Click the Links (Easiest)
1. Click on the links above
2. Firebase Console will open with index pre-configured
3. Click "Create Index" button
4. Wait 1-2 minutes for index to build

### Option 2: Manual Creation
1. Go to [Firebase Console](https://console.firebase.google.com/project/scouts-health-monitor-2025/firestore/indexes)
2. Click "Create Index" button
3. For **Readings**:
   - Collection ID: `readings`
   - Add field: `patientId` → Ascending
   - Add field: `timestamp` → Descending
   - Query scope: Collection
   - Click "Create"
4. For **Reminders**:
   - Collection ID: `reminders`
   - Add field: `patientId` → Ascending
   - Add field: `time` → Ascending
   - Query scope: Collection
   - Click "Create"

## Impact
- **Current**: Queries will fail until indexes are created
- **After**: Dashboard will load readings and reminders correctly

## Time to Build
- Usually takes **1-2 minutes**
- Status shown in Firebase Console Indexes tab
- App will automatically work once indexes are ready

---

**Action Required**: Create these indexes before adding health readings or reminders!

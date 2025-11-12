# GitHub Copilot Project Setup Prompt
You are helping build a full-stack Flutter + Firebase project called **Remote Patient Monitoring Compliance Coach** for the SciTech Innovation Hackathon 2025.

### 🎯 Goal
Build a **mobile app** that helps chronic patients (diabetes, hypertension, etc.) stay compliant with their treatment using:
- Smart reminders
- Gamified health tracking (badges, streaks, points)
- Simulated IoT health data (BP, glucose, steps)
- Secure sharing of progress with doctors via ABDM sandbox APIs (mocked)
- Attractive and clean UI for both patient and doctor dashboards

---

### 🧩 Architecture Overview
- **Frontend:** Flutter (mobile + optional web)
- **Backend:** Firebase (Auth, Firestore, Cloud Functions)
- **IoT Simulator:** Node.js script generating mock data
- **Doctor Dashboard:** Flutter Web or React (optional)
- **AI Agent (optional):** Simple adherence predictor in Python/FastAPI or Cloud Function
- **Notification System:** Firebase Cloud Messaging + flutter_local_notifications
- **Data Model:**
  - Patients, Doctors, Readings, Reminders, Gamification progress
  - Sample JSON structure:
    ```json
    {
      "patientId": "P001",
      "name": "Anjali",
      "conditions": ["diabetes"],
      "reminders": [{"type": "medicine", "time": "08:00", "label": "Metformin"}],
      "readings": [{"glucose": 112, "bp_sys": 122, "bp_dia": 82, "steps": 5200}],
      "points": 120,
      "streak": 5
    }
    ```

---

### 🧱 Project Modules to Implement
1. **Authentication**
   - Firebase email/password login
   - Role-based access (Patient / Doctor)
2. **Patient Dashboard**
   - Show upcoming reminders, health readings, progress graph
   - Button to mark a task as completed
3. **Reminder System**
   - Add/edit/delete medicine/exercise reminders
   - Use `flutter_local_notifications` for scheduling local alerts
4. **IoT Simulation**
   - Node.js script that randomly generates glucose/BP/steps data and writes to Firestore
5. **Gamification Engine**
   - Award points and badges for completed reminders or streaks
   - Store streak count and display earned badges
6. **Doctor Dashboard (optional)**
   - List assigned patients
   - Show adherence score and health trends
7. **ABDM Sandbox Integration**
   - Create a mock endpoint (Node/Firebase Function)
   - Convert readings into a FHIR Observation bundle
   - Simulate POST request to ABDM sandbox API
8. **Analytics**
   - Compute adherence percentage
   - Show progress graphs using `fl_chart`
9. **UI/UX**
   - Minimalistic, modern design with calming colors (blue/green)
   - Simple animations and progress visualization
10. **Demo Mode**
    - Preloaded patient account for demo use

---

### 🧰 Required Libraries
**Flutter**
firebase_core
firebase_auth
cloud_firestore
flutter_local_notifications
fl_chart
provider

markdown
Copy code

**Node.js (IoT simulator / mock API)**
express
firebase-admin
node-cron
axios

yaml
Copy code

---

### 💾 Folder Structure
/remote-patient-monitoring/
/mobile-app/
/lib/
main.dart
/screens/
/models/
/services/
/widgets/
/backend/
/functions/
/iot-simulator/
/docs/
.github/workflows/

yaml
Copy code

---

### ⚙️ Expected Behavior
- Patient logs in → sees dashboard
- App reminds patient to take medicine/exercise → patient marks as done
- IoT simulator feeds data → graphs update
- App shows streaks/badges → boosts motivation
- Doctor dashboard (optional) shows shared data → adherence score visible
- ABDM mock endpoint shows “FHIR data shared successfully” confirmation

---

### 🧪 Deliverables
- Working Flutter app (APK or web demo)
- IoT simulation script
- Firebase backend setup
- Optional doctor portal
- Demo video (2–3 minutes)
- Documentation (README + architecture diagram)

---

### 🧠 Coding Guidelines for Copilot
- Use clean modular code.
- Write short, readable methods.
- Use comments to explain logic clearly.
- Suggest UI with good spacing and card layout.
- Follow Flutter’s Material 3 guidelines.
- Keep naming consistent (`Patient`, `Reminder`, `Reading`).
- Do not hardcode sensitive keys or credentials.

---

### ✅ First Tasks for Copilot
1. Scaffold Flutter project with Firebase initialization and login screen.
2. Create models: `Patient`, `Reminder`, `Reading`.
3. Implement Firestore CRUD for reminders.
4. Implement IoT simulator (Node.js) that writes random readings every 10 minutes.
5. Build dashboard screen with chart and streak counter.
6. Add gamification logic and badge system.
7. Implement mock `shareToABDM()` function that prints or logs FHIR bundle JSON.
8. Suggest UI improvements (cards, color themes, charts).

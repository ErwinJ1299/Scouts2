import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/patient.dart';
import '../models/reminder.dart';
import '../models/reading.dart';
import '../models/gamification_progress.dart';

/// Firestore service for CRUD operations
class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ==================== PATIENTS ====================

  /// Create or update patient profile
  Future<void> savePatient(Patient patient) async {
    await _db.collection('patients').doc(patient.id).set(patient.toJson());
  }

  /// Get patient by ID
  Future<Patient?> getPatient(String patientId) async {
    final doc = await _db.collection('patients').doc(patientId).get();
    if (doc.exists) {
      return Patient.fromJson(doc.data()!);
    }
    return null;
  }

  /// Stream patient data
  Stream<Patient?> streamPatient(String patientId) {
    return _db.collection('patients').doc(patientId).snapshots().map(
          (doc) => doc.exists ? Patient.fromJson(doc.data()!) : null,
        );
  }

  /// Update patient points and streak
  Future<void> updatePatientGamification(
    String patientId,
    int points,
    int streak,
  ) async {
    await _db.collection('patients').doc(patientId).update({
      'points': points,
      'streak': streak,
    });
  }

  // ==================== REMINDERS ====================

  /// Add a new reminder
  Future<void> addReminder(Reminder reminder) async {
    await _db.collection('reminders').doc(reminder.id).set(reminder.toJson());
  }

  /// Update an existing reminder
  Future<void> updateReminder(Reminder reminder) async {
    await _db.collection('reminders').doc(reminder.id).update(reminder.toJson());
  }

  /// Delete a reminder
  Future<void> deleteReminder(String reminderId) async {
    await _db.collection('reminders').doc(reminderId).delete();
  }

  /// Get reminders for a patient
  Future<List<Reminder>> getReminders(String patientId) async {
    final snapshot = await _db
        .collection('reminders')
        .where('patientId', isEqualTo: patientId)
        .orderBy('time')
        .get();

    return snapshot.docs
        .map((doc) => Reminder.fromJson(doc.data()))
        .toList();
  }

  /// Stream reminders for a patient
  Stream<List<Reminder>> streamReminders(String patientId) {
    print('📋 Streaming reminders for patientId: $patientId');
    return _db
        .collection('reminders')
        .where('patientId', isEqualTo: patientId)
        .orderBy('time')
        .snapshots()
        .map((snapshot) {
          print('📋 Found ${snapshot.docs.length} reminders for $patientId');
          final reminders = snapshot.docs.map((doc) {
            final data = doc.data();
            print('   - Reminder: ${doc.id}, patientId: ${data['patientId']}');
            return Reminder.fromJson(data);
          }).toList();
          return reminders;
        });
  }

  // ==================== READINGS ====================

  /// Add a new health reading
  Future<void> addReading(Reading reading) async {
    // Generate a new document ID if not provided
    final docRef = reading.id.isEmpty
        ? _db.collection('readings').doc()
        : _db.collection('readings').doc(reading.id);
    
    // Update the reading with the generated ID
    final readingWithId = Reading(
      id: docRef.id,
      patientId: reading.patientId,
      createdAt: reading.createdAt,
      source: reading.source,
      glucose: reading.glucose,
      bpSystolic: reading.bpSystolic,
      bpDiastolic: reading.bpDiastolic,
      steps: reading.steps,
      heartRate: reading.heartRate,
      weight: reading.weight,
    );
    
    await docRef.set(readingWithId.toJson());
  }

  /// Get readings for a patient (limited to recent)
  Future<List<Reading>> getReadings(String patientId, {int limit = 30}) async {
    final snapshot = await _db
        .collection('readings')
        .where('patientId', isEqualTo: patientId)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .get();

    return snapshot.docs
        .map((doc) => Reading.fromJson(doc.data()))
        .toList();
  }

  /// Stream recent readings for a patient
  Stream<List<Reading>> streamReadings(String patientId, {int limit = 30}) {
    return _db
        .collection('readings')
        .where('patientId', isEqualTo: patientId)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Reading.fromJson(doc.data())).toList());
  }

  /// Get latest reading for a patient
  Future<Reading?> getLatestReading(String patientId) async {
    final snapshot = await _db
        .collection('readings')
        .where('patientId', isEqualTo: patientId)
        .orderBy('createdAt', descending: true)
        .limit(1)
        .get();

    if (snapshot.docs.isNotEmpty) {
      return Reading.fromJson(snapshot.docs.first.data());
    }
    return null;
  }

  // ==================== GAMIFICATION ====================

  /// Save or update gamification progress
  Future<void> saveGamificationProgress(GamificationProgress progress) async {
    await _db
        .collection('gamification')
        .doc(progress.id)
        .set(progress.toJson());
  }

  /// Get gamification progress for a patient
  Future<GamificationProgress?> getGamificationProgress(String patientId) async {
    final doc = await _db.collection('gamification').doc(patientId).get();
    if (doc.exists) {
      return GamificationProgress.fromJson(doc.data()!);
    }
    return null;
  }

  /// Stream gamification progress
  Stream<GamificationProgress?> streamGamificationProgress(String patientId) {
    return _db.collection('gamification').doc(patientId).snapshots().map(
          (doc) =>
              doc.exists ? GamificationProgress.fromJson(doc.data()!) : null,
        );
  }

  /// Award points and update streak
  Future<void> awardPoints(String patientId, int points) async {
    var progress = await getGamificationProgress(patientId);
    
    // Initialize gamification progress if it doesn't exist
    if (progress == null) {
      progress = GamificationProgress(
        id: patientId,
        patientId: patientId,
        totalPoints: 0,
        currentStreak: 0,
        longestStreak: 0,
        earnedBadges: [],
        tasksCompletedToday: 0,
        lastTaskCompletedAt: DateTime.now().subtract(const Duration(days: 2)), // Set to 2 days ago so first task sets streak to 1
        lastUpdated: DateTime.now(),
      );
    }
    
    final now = DateTime.now();
    var lastCompleted = progress.lastTaskCompletedAt;
    
    // FIX: If streak is 0 and lastTaskCompletedAt is recent, reset it to 2 days ago
    // This handles existing users who have the bug
    final nowDate = DateTime(now.year, now.month, now.day);
    var lastDate = DateTime(lastCompleted.year, lastCompleted.month, lastCompleted.day);
    var daysSinceLastTask = nowDate.difference(lastDate).inDays;
    
    if (progress.currentStreak == 0 && daysSinceLastTask <= 1) {
      print('⚠️ FIXING: Streak is 0 but lastCompleted is recent ($daysSinceLastTask days ago). Resetting to 2 days ago.');
      lastCompleted = now.subtract(const Duration(days: 2));
      lastDate = DateTime(lastCompleted.year, lastCompleted.month, lastCompleted.day);
      daysSinceLastTask = nowDate.difference(lastDate).inDays;
      print('   Fixed: Now $daysSinceLastTask days since last task');
    }
    
    // Calculate streak based on calendar days (not 24-hour periods)
    int newStreak = progress.currentStreak;
    
    print('🔥 Streak calculation:');
    print('   Last completed: ${lastDate.toString()}');
    print('   Now: ${nowDate.toString()}');
    print('   Days since last task: $daysSinceLastTask');
    print('   Current streak: ${progress.currentStreak}');
    
    if (daysSinceLastTask == 0) {
      // Same day, maintain streak
      newStreak = progress.currentStreak;
      print('   ➡️ Same day - maintaining streak: $newStreak');
    } else if (daysSinceLastTask == 1) {
      // Consecutive day, increment streak
      newStreak = progress.currentStreak + 1;
      print('   🔥 Consecutive day - incrementing streak: $newStreak');
    } else {
      // Streak broken, reset to 1
      newStreak = 1;
      print('   💔 Streak broken - resetting to: $newStreak');
    }

    final newProgress = progress.copyWith(
      totalPoints: progress.totalPoints + points,
      currentStreak: newStreak,
      longestStreak: newStreak > progress.longestStreak
          ? newStreak
          : progress.longestStreak,
      lastTaskCompletedAt: now,
      tasksCompletedToday: daysSinceLastTask == 0
          ? progress.tasksCompletedToday + 1
          : 1,
      lastUpdated: now,
    );

    await saveGamificationProgress(newProgress);
    
    // Also update patient model
    await updatePatientGamification(
      patientId,
      newProgress.totalPoints,
      newProgress.currentStreak,
    );

    // Check and award badges
    await _checkAndAwardBadges(patientId, newProgress);
  }

  /// Check if patient earned new badges
  Future<void> _checkAndAwardBadges(
    String patientId,
    GamificationProgress progress,
  ) async {
    final allBadges = Badge.getAllBadges();
    final earnedBadgeIds = List<String>.from(progress.earnedBadges);
    bool updated = false;

    for (final badge in allBadges) {
      if (!earnedBadgeIds.contains(badge.id)) {
        // Check if badge criteria met
        if (progress.totalPoints >= badge.pointsRequired) {
          earnedBadgeIds.add(badge.id);
          updated = true;
        }
      }
    }

    if (updated) {
      final newProgress = progress.copyWith(
        earnedBadges: earnedBadgeIds,
        lastUpdated: DateTime.now(),
      );
      await saveGamificationProgress(newProgress);
    }
  }

  // ==================== TASK COMPLETION ====================

  /// Mark a task/reminder as completed (awards points once per day)
  Future<bool> markTaskCompleted(String patientId, String reminderId, String taskType) async {
    try {
      // Check if already completed today
      final today = DateTime.now();
      final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
      
      final existingCompletion = await _db
          .collection('taskCompletions')
          .where('patientId', isEqualTo: patientId)
          .where('reminderId', isEqualTo: reminderId)
          .where('completionDate', isEqualTo: todayStr)
          .limit(1)
          .get();

      if (existingCompletion.docs.isNotEmpty) {
        // Already completed today
        return false;
      }

      // Award points based on task type
      int points = 10; // Default points
      switch (taskType.toLowerCase()) {
        case 'medicine':
          points = 10;
          break;
        case 'exercise':
          points = 15;
          break;
        case 'checkup':
          points = 20;
          break;
        case 'meal':
          points = 5;
          break;
        case 'water':
          points = 5;
          break;
      }

      // Create completion record
      final completionId = _db.collection('taskCompletions').doc().id;
      await _db.collection('taskCompletions').doc(completionId).set({
        'id': completionId,
        'patientId': patientId,
        'reminderId': reminderId,
        'completedAt': FieldValue.serverTimestamp(),
        'completionDate': todayStr,
        'taskType': taskType,
        'pointsAwarded': points,
      });

      // Award points
      await awardPoints(patientId, points);

      return true;
    } catch (e) {
      print('Error marking task completed: $e');
      return false;
    }
  }

  /// Check if a task was completed today
  Future<bool> isTaskCompletedToday(String patientId, String reminderId) async {
    try {
      final today = DateTime.now();
      final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
      
      final completion = await _db
          .collection('taskCompletions')
          .where('patientId', isEqualTo: patientId)
          .where('reminderId', isEqualTo: reminderId)
          .where('completionDate', isEqualTo: todayStr)
          .limit(1)
          .get();

      return completion.docs.isNotEmpty;
    } catch (e) {
      print('Error checking task completion: $e');
      return false;
    }
  }

  /// Get all task completions for today
  Stream<List<String>> streamTodayCompletedTaskIds(String patientId) {
    final today = DateTime.now();
    final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

    return _db
        .collection('taskCompletions')
        .where('patientId', isEqualTo: patientId)
        .where('completionDate', isEqualTo: todayStr)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()['reminderId'] as String).toList());
  }
}

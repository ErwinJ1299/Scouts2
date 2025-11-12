import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;
import '../models/reminder.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  /// Initialize the notification service
  Future<void> initialize() async {
    if (_initialized) return;

    try {
      // Initialize timezone database
      tz.initializeTimeZones();
      
      // Set location to Asia/Kolkata (Indian Standard Time)
      // Note: Asia/Kolkata is the official IANA timezone name for IST
      final location = tz.getLocation('Asia/Kolkata');
      tz.setLocalLocation(location);
      
      print('🌍 Timezone set to: ${location.name} (IST - Indian Standard Time)');
      print('🕐 Current local time: ${tz.TZDateTime.now(location)}');
    } catch (e) {
      print('⚠️ Timezone initialization error: $e');
      // Fallback to UTC if timezone fails
      tz.initializeTimeZones();
      final location = tz.getLocation('UTC');
      tz.setLocalLocation(location);
      print('🌍 Fallback timezone set to: UTC');
    }
    
    // Android initialization settings
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    
    // iOS initialization settings
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    _initialized = true;
  }

  /// Request notification permissions (especially for Android 13+)
  Future<bool> requestPermissions() async {
    if (!_initialized) await initialize();

    // Android 13+ requires runtime permission
    final androidPlugin = _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    
    if (androidPlugin != null) {
      // Request notification permission
      final granted = await androidPlugin.requestNotificationsPermission();
      print('Notification permission granted: $granted');
      
      // Request exact alarm permission (required for scheduled notifications)
      final exactAlarmGranted = await androidPlugin.requestExactAlarmsPermission();
      print('Exact alarm permission granted: $exactAlarmGranted');
      
      return (granted ?? false) && (exactAlarmGranted ?? false);
    }

    // iOS permissions
    final iosPlugin = _notifications.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    
    if (iosPlugin != null) {
      final granted = await iosPlugin.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return granted ?? false;
    }

    return true;
  }

  /// Handle notification tap
  void _onNotificationTapped(NotificationResponse response) {
    // TODO: Navigate to specific screen based on payload
    print('Notification tapped: ${response.payload}');
  }

  /// Schedule a test reminder that fires in 10 seconds (for debugging)
  Future<void> scheduleTestReminder(Reminder reminder) async {
    if (!_initialized) await initialize();

    final now = tz.TZDateTime.now(tz.local);
    final testTime = now.add(const Duration(seconds: 10));

    const androidDetails = AndroidNotificationDetails(
      'reminders',
      'Reminders',
      channelDescription: 'Health reminders and medication alerts',
      importance: Importance.high,
      priority: Priority.high,
      enableVibration: true,
      playSound: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    try {
      await _notifications.zonedSchedule(
        999998, // Test notification ID
        _getReminderTitle(reminder),
        '${_getReminderBody(reminder)} (TEST - 10 sec)',
        testTime,
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );

      print('🧪 Test reminder scheduled for 10 seconds from now');
      print('   Will fire at: $testTime');
    } catch (e) {
      print('❌ Error scheduling test reminder: $e');
    }
  }

  /// Schedule a reminder notification
  Future<void> scheduleReminder(Reminder reminder) async {
    if (!_initialized) await initialize();
    if (!reminder.isActive) return;

    // Cancel existing notifications for this reminder
    await cancelReminder(reminder.id);

    // Parse time (format: "HH:mm")
    final timeParts = reminder.time.split(':');
    final hour = int.parse(timeParts[0]);
    final minute = int.parse(timeParts[1]);

    // Get current time
    final now = tz.TZDateTime.now(tz.local);

    // Schedule for each selected day (schedule next 4 weeks to ensure coverage)
    for (final day in reminder.daysOfWeek) {
      // Convert our day (0=Sun, 6=Sat) to Dart's weekday (1=Mon, 7=Sun)
      final targetWeekday = day == 0 ? 7 : day;

      // Find next occurrence of this day
      var scheduledDate = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        hour,
        minute,
      );

      // Advance to the target day of week
      while (scheduledDate.weekday != targetWeekday || scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      // Schedule the next 4 occurrences (4 weeks) - they will auto-repeat
      for (int week = 0; week < 4; week++) {
        final notificationDate = scheduledDate.add(Duration(days: 7 * week));
        final notificationId = _generateNotificationId(reminder.id, day) + (week * 100);

        // Calculate time until notification
        final timeUntil = notificationDate.difference(now);
        final hoursUntil = timeUntil.inHours;
        final minutesUntil = timeUntil.inMinutes % 60;
        
        print('📅 Scheduling for ${_getDayName(day)} at $hour:${minute.toString().padLeft(2, '0')}');
        print('   Fire time: $notificationDate');
        print('   ⏰ Will ring in: ${hoursUntil}h ${minutesUntil}m from now');

        // Create notification details
        const androidDetails = AndroidNotificationDetails(
          'reminders',
          'Reminders',
          channelDescription: 'Health reminders and medication alerts',
          importance: Importance.high,
          priority: Priority.high,
          enableVibration: true,
          playSound: true,
          // Uses default notification sound
        );

        const iosDetails = DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        );

        final details = NotificationDetails(
          android: androidDetails,
          iOS: iosDetails,
        );

        // Schedule the notification (one-time, but we schedule 4 weeks worth)
        try {
          await _notifications.zonedSchedule(
            notificationId,
            _getReminderTitle(reminder),
            _getReminderBody(reminder),
            notificationDate,
            details,
            androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
          );

          print('   ✅ Scheduled notification ID: $notificationId');
        } catch (e) {
          print('   ❌ Error scheduling: $e');
        }
      }
    }
  }

  /// Cancel all notifications for a reminder
  Future<void> cancelReminder(String reminderId) async {
    if (!_initialized) await initialize();

    // Cancel notifications for all days (0-6) and all weeks (0-3)
    for (int day = 0; day < 7; day++) {
      for (int week = 0; week < 4; week++) {
        final notificationId = _generateNotificationId(reminderId, day) + (week * 100);
        await _notifications.cancel(notificationId);
      }
    }

    print('🗑️ Cancelled all notifications for reminder: $reminderId');
  }

  /// Cancel all notifications
  Future<void> cancelAll() async {
    if (!_initialized) await initialize();
    await _notifications.cancelAll();
    print('Cancelled all notifications');
  }

  /// Get pending notifications (for debugging)
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    if (!_initialized) await initialize();
    return await _notifications.pendingNotificationRequests();
  }

  /// Generate unique notification ID from reminder ID and day
  int _generateNotificationId(String reminderId, int day) {
    // Use hash code to generate integer ID
    final hash = reminderId.hashCode.abs() % 1000000; // Keep it within int range
    return hash * 10 + day; // Unique ID per day
  }

  /// Get reminder title for notification
  String _getReminderTitle(Reminder reminder) {
    switch (reminder.type) {
      case 'medicine':
        return '💊 Medicine Reminder';
      case 'exercise':
        return '🏃 Exercise Time';
      case 'checkup':
        return '🏥 Check-up Reminder';
      case 'meal':
        return '🍽️ Meal Time';
      case 'water':
        return '💧 Hydration Reminder';
      default:
        return '📌 Reminder';
    }
  }

  /// Get reminder body text
  String _getReminderBody(Reminder reminder) {
    return reminder.label;
  }

  /// Get day name for debugging
  String _getDayName(int day) {
    const days = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    return days[day];
  }

  /// Show immediate test notification
  Future<void> showTestNotification() async {
    if (!_initialized) await initialize();

    const androidDetails = AndroidNotificationDetails(
      'test',
      'Test Notifications',
      channelDescription: 'Test notification channel',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      999999,
      '🔔 Test Notification',
      'Notifications are working! You\'ll receive reminders at scheduled times.',
      details,
    );
  }
}

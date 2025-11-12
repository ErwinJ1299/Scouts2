import 'package:cloud_firestore/cloud_firestore.dart';

/// Badge model for gamification achievements
class Badge {
  final String id;
  final String name;
  final String description;
  final String iconEmoji;
  final int pointsRequired;

  Badge({
    required this.id,
    required this.name,
    required this.description,
    required this.iconEmoji,
    required this.pointsRequired,
  });

  /// Predefined badges
  static List<Badge> getAllBadges() {
    return [
      Badge(
        id: 'first_step',
        name: 'First Step',
        description: 'Complete your first task',
        iconEmoji: '🌟',
        pointsRequired: 10,
      ),
      Badge(
        id: 'week_warrior',
        name: 'Week Warrior',
        description: 'Maintain a 7-day streak',
        iconEmoji: '🔥',
        pointsRequired: 70,
      ),
      Badge(
        id: 'health_champion',
        name: 'Health Champion',
        description: 'Earn 100 points',
        iconEmoji: '🏆',
        pointsRequired: 100,
      ),
      Badge(
        id: 'consistency_king',
        name: 'Consistency King',
        description: 'Maintain a 30-day streak',
        iconEmoji: '👑',
        pointsRequired: 300,
      ),
    ];
  }
}

/// Gamification Progress model tracking patient's achievements
class GamificationProgress {
  final String id;
  final String patientId;
  final int totalPoints;
  final int currentStreak;
  final int longestStreak;
  final List<String> earnedBadges; // List of badge IDs
  final DateTime lastTaskCompletedAt;
  final int tasksCompletedToday;
  final DateTime lastUpdated;

  GamificationProgress({
    required this.id,
    required this.patientId,
    this.totalPoints = 0,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.earnedBadges = const [],
    required this.lastTaskCompletedAt,
    this.tasksCompletedToday = 0,
    required this.lastUpdated,
  });

  /// Convert to JSON for Firestore
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientId': patientId,
      'totalPoints': totalPoints,
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      'earnedBadges': earnedBadges,
      'lastTaskCompletedAt': Timestamp.fromDate(lastTaskCompletedAt),
      'tasksCompletedToday': tasksCompletedToday,
      'lastUpdated': Timestamp.fromDate(lastUpdated),
    };
  }

  /// Create from Firestore document
  factory GamificationProgress.fromJson(Map<String, dynamic> json) {
    return GamificationProgress(
      id: json['id'] ?? '',
      patientId: json['patientId'] ?? '',
      totalPoints: json['totalPoints'] ?? 0,
      currentStreak: json['currentStreak'] ?? 0,
      longestStreak: json['longestStreak'] ?? 0,
      earnedBadges: List<String>.from(json['earnedBadges'] ?? []),
      lastTaskCompletedAt:
          (json['lastTaskCompletedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      tasksCompletedToday: json['tasksCompletedToday'] ?? 0,
      lastUpdated: (json['lastUpdated'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Create a copy with updated fields
  GamificationProgress copyWith({
    String? id,
    String? patientId,
    int? totalPoints,
    int? currentStreak,
    int? longestStreak,
    List<String>? earnedBadges,
    DateTime? lastTaskCompletedAt,
    int? tasksCompletedToday,
    DateTime? lastUpdated,
  }) {
    return GamificationProgress(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      totalPoints: totalPoints ?? this.totalPoints,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      earnedBadges: earnedBadges ?? this.earnedBadges,
      lastTaskCompletedAt: lastTaskCompletedAt ?? this.lastTaskCompletedAt,
      tasksCompletedToday: tasksCompletedToday ?? this.tasksCompletedToday,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  /// Calculate current level based on points (100 points per level)
  int get level {
    return (totalPoints / 100).floor() + 1;
  }

  /// Check if a specific badge is earned
  bool hasBadge(String badgeId) {
    return earnedBadges.contains(badgeId);
  }

  /// Get list of earned badge objects
  List<Badge> getEarnedBadgeObjects() {
    return Badge.getAllBadges()
        .where((badge) => earnedBadges.contains(badge.id))
        .toList();
  }

  /// Get list of available (not yet earned) badge objects
  List<Badge> getAvailableBadgeObjects() {
    return Badge.getAllBadges()
        .where((badge) => !earnedBadges.contains(badge.id))
        .toList();
  }
}

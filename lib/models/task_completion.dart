import 'package:cloud_firestore/cloud_firestore.dart';

/// Model to track daily task completions (for reminders)
class TaskCompletion {
  final String id;
  final String patientId;
  final String reminderId;
  final DateTime completedAt;
  final String taskType; // 'medicine', 'exercise', etc.
  final int pointsAwarded;

  TaskCompletion({
    required this.id,
    required this.patientId,
    required this.reminderId,
    required this.completedAt,
    required this.taskType,
    this.pointsAwarded = 10,
  });

  /// Convert to JSON for Firestore
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientId': patientId,
      'reminderId': reminderId,
      'completedAt': Timestamp.fromDate(completedAt),
      'taskType': taskType,
      'pointsAwarded': pointsAwarded,
    };
  }

  /// Create from Firestore document
  factory TaskCompletion.fromJson(Map<String, dynamic> json) {
    return TaskCompletion(
      id: json['id'] ?? '',
      patientId: json['patientId'] ?? '',
      reminderId: json['reminderId'] ?? '',
      completedAt: (json['completedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      taskType: json['taskType'] ?? '',
      pointsAwarded: json['pointsAwarded'] ?? 10,
    );
  }

  /// Get the date (without time) for comparison
  String get completionDate {
    return '${completedAt.year}-${completedAt.month.toString().padLeft(2, '0')}-${completedAt.day.toString().padLeft(2, '0')}';
  }
}

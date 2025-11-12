import 'package:cloud_firestore/cloud_firestore.dart';

/// Reminder model for medicine, exercise, or other health tasks
class Reminder {
  final String id;
  final String patientId;
  final String type; // 'medicine', 'exercise', 'checkup'
  final String label; // e.g., 'Metformin', 'Morning Walk'
  final String time; // e.g., '08:00', '18:30'
  final List<int> daysOfWeek; // 0=Sunday, 1=Monday, ..., 6=Saturday
  final bool isActive;
  final DateTime createdAt;

  Reminder({
    required this.id,
    required this.patientId,
    required this.type,
    required this.label,
    required this.time,
    required this.daysOfWeek,
    this.isActive = true,
    required this.createdAt,
  });

  /// Convert Reminder to JSON for Firestore
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientId': patientId,
      'type': type,
      'label': label,
      'time': time,
      'daysOfWeek': daysOfWeek,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  /// Create Reminder from Firestore document
  factory Reminder.fromJson(Map<String, dynamic> json) {
    return Reminder(
      id: json['id'] ?? '',
      patientId: json['patientId'] ?? '',
      type: json['type'] ?? 'medicine',
      label: json['label'] ?? '',
      time: json['time'] ?? '08:00',
      daysOfWeek: List<int>.from(json['daysOfWeek'] ?? [0, 1, 2, 3, 4, 5, 6]),
      isActive: json['isActive'] ?? true,
      createdAt: (json['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Create a copy with updated fields
  Reminder copyWith({
    String? id,
    String? patientId,
    String? type,
    String? label,
    String? time,
    List<int>? daysOfWeek,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return Reminder(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      type: type ?? this.type,
      label: label ?? this.label,
      time: time ?? this.time,
      daysOfWeek: daysOfWeek ?? this.daysOfWeek,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Get display icon based on reminder type
  String getIconEmoji() {
    switch (type.toLowerCase()) {
      case 'medicine':
        return '💊';
      case 'exercise':
        return '🏃';
      case 'checkup':
        return '🏥';
      default:
        return '📌';
    }
  }
}

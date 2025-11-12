import 'package:cloud_firestore/cloud_firestore.dart';

/// Patient model representing a user in the system
class Patient {
  final String id;
  final String name;
  final String email;
  final String role; // 'patient' or 'doctor'
  final List<String> conditions; // e.g., ['diabetes', 'hypertension']
  final int points;
  final int streak;
  final DateTime createdAt;
  final String? doctorId; // Optional: assigned doctor
  
  // ABDM Integration
  final String? abhaNumber; // 14-digit ABHA number (e.g., "12-3456-7890-1234")
  final String? abhaAddress; // ABHA address (e.g., "username@abdm")
  final bool abhaLinked; // Whether ABHA is linked
  
  // Personal Information
  final String? gender; // 'Male', 'Female', 'Other'
  final DateTime? dateOfBirth;
  final int? age; // Calculated from DOB
  
  // Target Goals
  // Legacy single-value targets (kept for backward-compat and quick checks)
  final int? targetBpSystolic;
  final int? targetBpDiastolic;
  // New: BP target ranges
  final int? targetBpSystolicMin;
  final int? targetBpSystolicMax;
  final int? targetBpDiastolicMin;
  final int? targetBpDiastolicMax;
  final int? targetGlucoseMin;
  final int? targetGlucoseMax;
  final double? targetWeight;

  Patient({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.conditions,
    this.points = 0,
    this.streak = 0,
    required this.createdAt,
    this.doctorId,
    this.abhaNumber,
    this.abhaAddress,
    this.abhaLinked = false,
    this.gender,
    this.dateOfBirth,
    this.age,
    this.targetBpSystolic,
    this.targetBpDiastolic,
    this.targetBpSystolicMin,
    this.targetBpSystolicMax,
    this.targetBpDiastolicMin,
    this.targetBpDiastolicMax,
    this.targetGlucoseMin,
    this.targetGlucoseMax,
    this.targetWeight,
  });

  /// Convert Patient to JSON for Firestore
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'conditions': conditions,
      'points': points,
      'streak': streak,
      'createdAt': Timestamp.fromDate(createdAt),
      'doctorId': doctorId,
      'abhaNumber': abhaNumber,
      'abhaAddress': abhaAddress,
      'abhaLinked': abhaLinked,
      'gender': gender,
      'dateOfBirth': dateOfBirth != null ? Timestamp.fromDate(dateOfBirth!) : null,
      'age': age,
      'targetBpSystolic': targetBpSystolic,
      'targetBpDiastolic': targetBpDiastolic,
      'targetBpSystolicMin': targetBpSystolicMin,
      'targetBpSystolicMax': targetBpSystolicMax,
      'targetBpDiastolicMin': targetBpDiastolicMin,
      'targetBpDiastolicMax': targetBpDiastolicMax,
      'targetGlucoseMin': targetGlucoseMin,
      'targetGlucoseMax': targetGlucoseMax,
      'targetWeight': targetWeight,
    };
  }

  /// Create Patient from Firestore document
  factory Patient.fromJson(Map<String, dynamic> json) {
    // Backward-compat: If only legacy single-value BP targets exist,
    // mirror them into the new min/max fields so UI can display ranges.
    final int? legacySys = json['targetBpSystolic'];
    final int? legacyDia = json['targetBpDiastolic'];

    final int? sysMin = json['targetBpSystolicMin'] ?? legacySys;
    final int? sysMax = json['targetBpSystolicMax'] ?? legacySys;
    final int? diaMin = json['targetBpDiastolicMin'] ?? legacyDia;
    final int? diaMax = json['targetBpDiastolicMax'] ?? legacyDia;

    return Patient(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'patient',
      conditions: List<String>.from(json['conditions'] ?? []),
      points: json['points'] ?? 0,
      streak: json['streak'] ?? 0,
      createdAt: (json['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      doctorId: json['doctorId'],
      abhaNumber: json['abhaNumber'],
      abhaAddress: json['abhaAddress'],
      abhaLinked: json['abhaLinked'] ?? false,
      gender: json['gender'],
      dateOfBirth: (json['dateOfBirth'] as Timestamp?)?.toDate(),
      age: json['age'],
      targetBpSystolic: legacySys,
      targetBpDiastolic: legacyDia,
      targetBpSystolicMin: sysMin,
      targetBpSystolicMax: sysMax,
      targetBpDiastolicMin: diaMin,
      targetBpDiastolicMax: diaMax,
      targetGlucoseMin: json['targetGlucoseMin'],
      targetGlucoseMax: json['targetGlucoseMax'],
      targetWeight: json['targetWeight']?.toDouble(),
    );
  }

  /// Create a copy with updated fields
  Patient copyWith({
    String? id,
    String? name,
    String? email,
    String? role,
    List<String>? conditions,
    int? points,
    int? streak,
    DateTime? createdAt,
    String? doctorId,
    String? abhaNumber,
    String? abhaAddress,
    bool? abhaLinked,
    String? gender,
    DateTime? dateOfBirth,
    int? age,
    int? targetBpSystolic,
    int? targetBpDiastolic,
    int? targetBpSystolicMin,
    int? targetBpSystolicMax,
    int? targetBpDiastolicMin,
    int? targetBpDiastolicMax,
    int? targetGlucoseMin,
    int? targetGlucoseMax,
    double? targetWeight,
  }) {
    return Patient(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      conditions: conditions ?? this.conditions,
      points: points ?? this.points,
      streak: streak ?? this.streak,
      createdAt: createdAt ?? this.createdAt,
      doctorId: doctorId ?? this.doctorId,
      abhaNumber: abhaNumber ?? this.abhaNumber,
      abhaAddress: abhaAddress ?? this.abhaAddress,
      abhaLinked: abhaLinked ?? this.abhaLinked,
      gender: gender ?? this.gender,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      age: age ?? this.age,
      targetBpSystolic: targetBpSystolic ?? this.targetBpSystolic,
      targetBpDiastolic: targetBpDiastolic ?? this.targetBpDiastolic,
      targetBpSystolicMin: targetBpSystolicMin ?? this.targetBpSystolicMin,
      targetBpSystolicMax: targetBpSystolicMax ?? this.targetBpSystolicMax,
      targetBpDiastolicMin: targetBpDiastolicMin ?? this.targetBpDiastolicMin,
      targetBpDiastolicMax: targetBpDiastolicMax ?? this.targetBpDiastolicMax,
      targetGlucoseMin: targetGlucoseMin ?? this.targetGlucoseMin,
      targetGlucoseMax: targetGlucoseMax ?? this.targetGlucoseMax,
      targetWeight: targetWeight ?? this.targetWeight,
    );
  }
}

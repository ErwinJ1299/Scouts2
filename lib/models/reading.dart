import 'package:cloud_firestore/cloud_firestore.dart';

/// Reading model for health metrics (glucose, BP, steps, etc.)
class Reading {
  final String id;
  final String patientId;
  final double? glucose; // mg/dL
  final int? bpSystolic; // mmHg
  final int? bpDiastolic; // mmHg
  final int? steps; // daily step count
  final double? heartRate; // bpm
  final double? weight; // kg
  final DateTime createdAt;
  final String source; // 'manual', 'iot', 'wearable'

  Reading({
    required this.id,
    required this.patientId,
    this.glucose,
    this.bpSystolic,
    this.bpDiastolic,
    this.steps,
    this.heartRate,
    this.weight,
    required this.createdAt,
    this.source = 'manual',
  });

  /// Convert Reading to JSON for Firestore
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientId': patientId,
      'glucose': glucose,
      'bpSystolic': bpSystolic,
      'bpDiastolic': bpDiastolic,
      'steps': steps,
      'heartRate': heartRate,
      'weight': weight,
      'createdAt': Timestamp.fromDate(createdAt),
      'timestamp': Timestamp.fromDate(createdAt), // Keep for backwards compatibility
      'source': source,
    };
  }

  /// Create Reading from Firestore document
  factory Reading.fromJson(Map<String, dynamic> json) {
    return Reading(
      id: json['id'] ?? '',
      patientId: json['patientId'] ?? '',
      glucose: json['glucose']?.toDouble(),
      bpSystolic: json['bpSystolic']?.toInt(),
      bpDiastolic: json['bpDiastolic']?.toInt(),
      steps: json['steps']?.toInt(),
      heartRate: json['heartRate']?.toDouble(),
      weight: json['weight']?.toDouble(),
      createdAt: (json['createdAt'] as Timestamp?)?.toDate() ?? 
                 (json['timestamp'] as Timestamp?)?.toDate() ?? 
                 DateTime.now(), // Try createdAt first, fallback to timestamp
      source: json['source'] ?? 'manual',
    );
  }

  /// Create a copy with updated fields
  Reading copyWith({
    String? id,
    String? patientId,
    double? glucose,
    int? bpSystolic,
    int? bpDiastolic,
    int? steps,
    double? heartRate,
    double? weight,
    DateTime? createdAt,
    String? source,
  }) {
    return Reading(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      glucose: glucose ?? this.glucose,
      bpSystolic: bpSystolic ?? this.bpSystolic,
      bpDiastolic: bpDiastolic ?? this.bpDiastolic,
      steps: steps ?? this.steps,
      heartRate: heartRate ?? this.heartRate,
      weight: weight ?? this.weight,
      createdAt: createdAt ?? this.createdAt,
      source: source ?? this.source,
    );
  }

  /// Get blood pressure display string
  String? getBpDisplay() {
    if (bpSystolic != null && bpDiastolic != null) {
      return '$bpSystolic/$bpDiastolic mmHg';
    }
    return null;
  }
}

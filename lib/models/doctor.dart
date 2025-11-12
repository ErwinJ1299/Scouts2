import 'package:cloud_firestore/cloud_firestore.dart';

/// Doctor model representing healthcare provider in the system
class Doctor {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String specialization;
  final String? licenseNumber;
  final String? hospital;
  final List<String> assignedPatientIds;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Doctor({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    required this.specialization,
    this.licenseNumber,
    this.hospital,
    this.assignedPatientIds = const [],
    required this.createdAt,
    this.updatedAt,
  });

  /// Create Doctor from Firestore document
  factory Doctor.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Doctor(
      id: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'],
      specialization: data['specialization'] ?? '',
      licenseNumber: data['licenseNumber'],
      hospital: data['hospital'],
      assignedPatientIds: List<String>.from(data['assignedPatientIds'] ?? []),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: data['updatedAt'] != null 
          ? (data['updatedAt'] as Timestamp).toDate() 
          : null,
    );
  }

  /// Convert Doctor to Firestore map
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'specialization': specialization,
      'licenseNumber': licenseNumber,
      'hospital': hospital,
      'assignedPatientIds': assignedPatientIds,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }

  /// Create a copy with updated fields
  Doctor copyWith({
    String? name,
    String? email,
    String? phone,
    String? specialization,
    String? licenseNumber,
    String? hospital,
    List<String>? assignedPatientIds,
    DateTime? updatedAt,
  }) {
    return Doctor(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      specialization: specialization ?? this.specialization,
      licenseNumber: licenseNumber ?? this.licenseNumber,
      hospital: hospital ?? this.hospital,
      assignedPatientIds: assignedPatientIds ?? this.assignedPatientIds,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Get total number of assigned patients
  int get patientCount => assignedPatientIds.length;

  @override
  String toString() {
    return 'Doctor(id: $id, name: $name, specialization: $specialization, patients: ${assignedPatientIds.length})';
  }
}

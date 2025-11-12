import 'package:cloud_firestore/cloud_firestore.dart';

/// Clinical note added by doctor for a patient
class ClinicalNote {
  final String id;
  final String patientId;
  final String doctorId;
  final String doctorName;
  final String note;
  final String? recommendation;
  final String? diagnosis;
  final List<String>? medications;
  final String? followUpDate;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool isPriority;

  ClinicalNote({
    required this.id,
    required this.patientId,
    required this.doctorId,
    required this.doctorName,
    required this.note,
    this.recommendation,
    this.diagnosis,
    this.medications,
    this.followUpDate,
    required this.createdAt,
    this.updatedAt,
    this.isPriority = false,
  });

  /// Create ClinicalNote from Firestore document
  factory ClinicalNote.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ClinicalNote(
      id: doc.id,
      patientId: data['patientId'] ?? '',
      doctorId: data['doctorId'] ?? '',
      doctorName: data['doctorName'] ?? '',
      note: data['note'] ?? '',
      recommendation: data['recommendation'],
      diagnosis: data['diagnosis'],
      medications: data['medications'] != null 
          ? List<String>.from(data['medications']) 
          : null,
      followUpDate: data['followUpDate'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: data['updatedAt'] != null 
          ? (data['updatedAt'] as Timestamp).toDate() 
          : null,
      isPriority: data['isPriority'] ?? false,
    );
  }

  /// Convert ClinicalNote to Firestore map
  Map<String, dynamic> toFirestore() {
    return {
      'patientId': patientId,
      'doctorId': doctorId,
      'doctorName': doctorName,
      'note': note,
      'recommendation': recommendation,
      'diagnosis': diagnosis,
      'medications': medications,
      'followUpDate': followUpDate,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'isPriority': isPriority,
    };
  }

  /// Create a copy with updated fields
  ClinicalNote copyWith({
    String? note,
    String? recommendation,
    String? diagnosis,
    List<String>? medications,
    String? followUpDate,
    DateTime? updatedAt,
    bool? isPriority,
  }) {
    return ClinicalNote(
      id: id,
      patientId: patientId,
      doctorId: doctorId,
      doctorName: doctorName,
      note: note ?? this.note,
      recommendation: recommendation ?? this.recommendation,
      diagnosis: diagnosis ?? this.diagnosis,
      medications: medications ?? this.medications,
      followUpDate: followUpDate ?? this.followUpDate,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isPriority: isPriority ?? this.isPriority,
    );
  }

  /// Get formatted date string
  String get formattedDate {
    final now = DateTime.now();
    final difference = now.difference(createdAt);
    
    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return '$weeks week${weeks > 1 ? 's' : ''} ago';
    } else {
      final months = (difference.inDays / 30).floor();
      return '$months month${months > 1 ? 's' : ''} ago';
    }
  }

  @override
  String toString() {
    return 'ClinicalNote(id: $id, patientId: $patientId, doctorName: $doctorName, date: $formattedDate)';
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/doctor.dart';
import '../models/patient.dart';
import '../models/clinical_note.dart';
import '../models/reading.dart';

/// Service for doctor-related operations
class DoctorService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Get doctor by ID
  Future<Doctor?> getDoctor(String doctorId) async {
    try {
      final doc = await _firestore.collection('doctors').doc(doctorId).get();
      if (doc.exists) {
        return Doctor.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Error fetching doctor: $e');
    }
  }

  /// Create or update doctor profile
  Future<void> saveDoctor(Doctor doctor) async {
    try {
      await _firestore.collection('doctors').doc(doctor.id).set(
            doctor.toFirestore(),
            SetOptions(merge: true),
          );
    } catch (e) {
      throw Exception('Error saving doctor: $e');
    }
  }

  /// Get all patients assigned to a doctor
  Future<List<Patient>> getAssignedPatients(String doctorId) async {
    try {
      final doctor = await getDoctor(doctorId);
      if (doctor == null || doctor.assignedPatientIds.isEmpty) {
        return [];
      }

      final List<Patient> patients = [];
      for (final patientId in doctor.assignedPatientIds) {
        final doc = await _firestore.collection('patients').doc(patientId).get();
        if (doc.exists) {
          patients.add(Patient.fromJson({...doc.data()!, 'id': doc.id}));
        }
      }
      return patients;
    } catch (e) {
      throw Exception('Error fetching patients: $e');
    }
  }

  /// Get patient by ID (for doctor to view)
  Future<Patient?> getPatient(String patientId) async {
    try {
      final doc = await _firestore.collection('patients').doc(patientId).get();
      if (doc.exists) {
        return Patient.fromJson({...doc.data()!, 'id': doc.id});
      }
      return null;
    } catch (e) {
      throw Exception('Error fetching patient: $e');
    }
  }

  /// Get patient's health readings
  Future<List<Reading>> getPatientReadings(String patientId, {int? limit}) async {
    try {
      print('📊 Doctor fetching readings for patient: $patientId');
      Query query = _firestore
          .collection('readings')
          .where('patientId', isEqualTo: patientId)
          .orderBy('createdAt', descending: true);

      if (limit != null) {
        query = query.limit(limit);
      }

      final snapshot = await query.get();
      print('   Found ${snapshot.docs.length} readings');
      final readings = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return Reading.fromJson({...data, 'id': doc.id});
      }).toList();
      
      if (readings.isNotEmpty) {
        print('   Sample reading: glucose=${readings.first.glucose}, bp=${readings.first.bpSystolic}/${readings.first.bpDiastolic}');
      }
      
      return readings;
    } catch (e) {
      print('❌ Error fetching readings: $e');
      throw Exception('Error fetching readings: $e');
    }
  }

  /// Add clinical note for a patient
  Future<void> addClinicalNote(ClinicalNote note) async {
    try {
      await _firestore.collection('clinicalNotes').add(note.toFirestore());
    } catch (e) {
      throw Exception('Error adding clinical note: $e');
    }
  }

  /// Get clinical notes for a patient
  Future<List<ClinicalNote>> getPatientNotes(String patientId) async {
    try {
      final snapshot = await _firestore
          .collection('clinicalNotes')
          .where('patientId', isEqualTo: patientId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => ClinicalNote.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Error fetching clinical notes: $e');
    }
  }

  /// Update clinical note
  Future<void> updateClinicalNote(ClinicalNote note) async {
    try {
      await _firestore.collection('clinicalNotes').doc(note.id).update(
            note.copyWith(updatedAt: DateTime.now()).toFirestore(),
          );
    } catch (e) {
      throw Exception('Error updating clinical note: $e');
    }
  }

  /// Delete clinical note
  Future<void> deleteClinicalNote(String noteId) async {
    try {
      await _firestore.collection('clinicalNotes').doc(noteId).delete();
    } catch (e) {
      throw Exception('Error deleting clinical note: $e');
    }
  }

  /// Assign patient to doctor
  Future<void> assignPatient(String doctorId, String patientId) async {
    try {
      final doctor = await getDoctor(doctorId);
      if (doctor != null) {
        final updatedPatientIds = [...doctor.assignedPatientIds];
        if (!updatedPatientIds.contains(patientId)) {
          updatedPatientIds.add(patientId);
          await _firestore.collection('doctors').doc(doctorId).update({
            'assignedPatientIds': updatedPatientIds,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
      }
    } catch (e) {
      throw Exception('Error assigning patient: $e');
    }
  }

  /// Remove patient from doctor's list
  Future<void> removePatient(String doctorId, String patientId) async {
    try {
      final doctor = await getDoctor(doctorId);
      if (doctor != null) {
        final updatedPatientIds = [...doctor.assignedPatientIds];
        updatedPatientIds.remove(patientId);
        await _firestore.collection('doctors').doc(doctorId).update({
          'assignedPatientIds': updatedPatientIds,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      throw Exception('Error removing patient: $e');
    }
  }

  /// Search patients (for assignment)
  Future<List<Patient>> searchPatients(String query) async {
    try {
      final snapshot = await _firestore
          .collection('patients')
          .where('name', isGreaterThanOrEqualTo: query)
          .where('name', isLessThanOrEqualTo: '$query\uf8ff')
          .limit(10)
          .get();

      return snapshot.docs.map((doc) => Patient.fromJson({...doc.data(), 'id': doc.id})).toList();
    } catch (e) {
      throw Exception('Error searching patients: $e');
    }
  }

  /// Stream of assigned patients
  Stream<List<Patient>> streamAssignedPatients(String doctorId) {
    return _firestore.collection('doctors').doc(doctorId).snapshots().asyncMap((doc) async {
      if (!doc.exists) {
        print('🔍 Doctor document does not exist: $doctorId');
        return [];
      }
      
      final doctor = Doctor.fromFirestore(doc);
      print('🔍 Doctor ${doctor.name} has ${doctor.assignedPatientIds.length} assigned patient IDs: ${doctor.assignedPatientIds}');
      
      if (doctor.assignedPatientIds.isEmpty) return [];

      final List<Patient> patients = [];
      for (final patientId in doctor.assignedPatientIds) {
        print('🔍 Fetching patient document: $patientId');
        final patientDoc = await _firestore.collection('patients').doc(patientId).get();
        if (patientDoc.exists) {
          print('✅ Patient document found: $patientId');
          patients.add(Patient.fromJson({...patientDoc.data()!, 'id': patientDoc.id}));
        } else {
          print('❌ Patient document NOT found in patients collection: $patientId');
          // Try to get from users collection if patient document doesn't exist
          final userDoc = await _firestore.collection('users').doc(patientId).get();
          if (userDoc.exists) {
            print('✅ Found user document, creating patient from user: $patientId');
            final userData = userDoc.data()!;
            // Create a basic patient object from user data
            patients.add(Patient(
              id: patientId,
              email: userData['email'] ?? 'Unknown',
              name: userData['name'] ?? userData['email'] ?? 'Unknown Patient',
              role: 'patient',
              age: null,
              gender: null,
              conditions: [],
              points: 0,
              streak: 0,
              createdAt: DateTime.now(),
            ));
          } else {
            print('❌ No user document found either: $patientId');
          }
        }
      }
      print('✅ Returning ${patients.length} patients');
      return patients;
    });
  }

  /// Stream of clinical notes for a patient
  Stream<List<ClinicalNote>> streamPatientNotes(String patientId) {
    return _firestore
        .collection('clinicalNotes')
        .where('patientId', isEqualTo: patientId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => ClinicalNote.fromFirestore(doc)).toList());
  }
}

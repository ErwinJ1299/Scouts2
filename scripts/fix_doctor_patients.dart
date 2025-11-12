import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

/// Script to clean up invalid patient IDs from doctor's assignedPatientIds
void main() async {
  // Initialize Firebase
  await Firebase.initializeApp();
  
  final firestore = FirebaseFirestore.instance;
  
  // Doctor ID
  const doctorId = 'gfC9mlvU05QpaWh6Y8T3F9FBhIJ2';
  
  print('🔧 Cleaning up doctor assigned patients...');
  
  // Get doctor document
  final doctorDoc = await firestore.collection('doctors').doc(doctorId).get();
  
  if (!doctorDoc.exists) {
    print('❌ Doctor document not found!');
    return;
  }
  
  final data = doctorDoc.data()!;
  final assignedPatientIds = List<String>.from(data['assignedPatientIds'] ?? []);
  
  print('📋 Current assigned patient IDs: $assignedPatientIds');
  
  // Verify each patient ID exists in users collection
  final validPatientIds = <String>[];
  
  for (final patientId in assignedPatientIds) {
    final userDoc = await firestore.collection('users').doc(patientId).get();
    
    if (userDoc.exists) {
      final userData = userDoc.data()!;
      if (userData['role'] == 'patient') {
        validPatientIds.add(patientId);
        print('✅ Valid patient: $patientId (${userData['email']})');
      } else {
        print('⚠️  Skipping $patientId - not a patient (role: ${userData['role']})');
      }
    } else {
      print('❌ Removing invalid patient ID: $patientId (user does not exist)');
    }
  }
  
  // Update doctor document with only valid patient IDs
  await firestore.collection('doctors').doc(doctorId).update({
    'assignedPatientIds': validPatientIds,
    'updatedAt': FieldValue.serverTimestamp(),
  });
  
  print('');
  print('✨ Cleanup complete!');
  print('   Removed: ${assignedPatientIds.length - validPatientIds.length} invalid IDs');
  print('   Valid patients remaining: ${validPatientIds.length}');
  
  // Exit
  print('');
  print('Press Ctrl+C to exit or wait for automatic exit...');
  await Future.delayed(Duration(seconds: 2));
}

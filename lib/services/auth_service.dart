import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// User roles in the system
enum UserRole {
  patient,
  doctor,
}

/// Authentication service using Firebase Auth
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Get current user
  User? get currentUser => _auth.currentUser;

  /// Stream of auth state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Sign in with email and password
  Future<UserCredential?> signInWithEmailPassword(
    String email,
    String password,
  ) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  /// Register new user with email and password
  Future<UserCredential?> registerWithEmailPassword(
    String email,
    String password, {
    UserRole role = UserRole.patient,
  }) async {
    UserCredential? credential;
    String? userId;
    
    try {
      print('🔐 Starting registration for: $email as ${role.name}');
      credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      userId = credential.user?.uid;
      print('✅ Firebase Auth user created: $userId');
    } on FirebaseAuthException catch (e) {
      print('❌ Firebase Auth error: ${e.code} - ${e.message}');
      throw _handleAuthException(e);
    } catch (e) {
      print('❌ Unexpected error during auth: $e');
      // Even if there's a casting error, try to get the current user
      final currentUser = _auth.currentUser;
      if (currentUser != null) {
        print('⚠️ Got user from currentUser instead: ${currentUser.uid}');
        userId = currentUser.uid;
      } else {
        rethrow;
      }
    }
    
    // Store user role in Firestore (even if credential has issues)
    if (userId != null) {
      try {
        print('💾 Writing users document for: $userId...');
        await _firestore.collection('users').doc(userId).set({
          'email': email,
          'role': role.name,
          'createdAt': FieldValue.serverTimestamp(),
        });
        print('✅ Users document created with role: ${role.name}');
        
        // Wait a moment for Firestore to propagate
        await Future.delayed(Duration(milliseconds: 500));
        
        // Verify the document was created
        final doc = await _firestore.collection('users').doc(userId).get();
        print('🔍 Verification - Document exists: ${doc.exists}');
        if (doc.exists) {
          print('📊 Verification - Document data: ${doc.data()}');
        }
      } catch (e) {
        print('❌ Error creating users document: $e');
        rethrow;
      }
    }
    
    return credential;
  }

  /// Get user role from Firestore
  Future<UserRole?> getUserRole(String userId) async {
    try {
      print('🔍 Fetching role for userId: $userId');
      final doc = await _firestore.collection('users').doc(userId).get();
      print('📄 Document exists: ${doc.exists}');
      if (doc.exists) {
        final data = doc.data();
        print('📊 Document data: $data');
        final roleString = data?['role'] as String?;
        print('👤 Role string: $roleString');
        if (roleString == 'doctor') {
          print('✅ Returning UserRole.doctor');
          return UserRole.doctor;
        } else {
          print('✅ Returning UserRole.patient');
          return UserRole.patient;
        }
      }
      print('⚠️ Document does not exist, returning null');
      return null;
    } catch (e) {
      print('❌ Error fetching user role: $e');
      return null;
    }
  }

  /// Get current user role
  Future<UserRole?> getCurrentUserRole() async {
    final user = currentUser;
    if (user == null) return null;
    return await getUserRole(user.uid);
  }

  /// Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Reset password
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  /// Update user display name
  Future<void> updateDisplayName(String displayName) async {
    await currentUser?.updateDisplayName(displayName);
  }

  /// Handle Firebase Auth exceptions
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found with this email.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'invalid-email':
        return 'Invalid email address.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'operation-not-allowed':
        return 'Operation not allowed. Please contact support.';
      case 'user-disabled':
        return 'This account has been disabled.';
      default:
        return 'Authentication error: ${e.message}';
    }
  }
}

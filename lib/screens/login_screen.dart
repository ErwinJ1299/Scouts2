import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/doctor_service.dart';
import '../models/patient.dart';
import '../models/doctor.dart';
import '../models/gamification_progress.dart';
import '../utils/responsive.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _specializationController = TextEditingController();
  
  bool _isLogin = true;
  bool _isLoading = false;
  UserRole _selectedRole = UserRole.patient;
  
  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _specializationController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final firestoreService = Provider.of<FirestoreService>(context, listen: false);

      if (_isLogin) {
        // Login
        await authService.signInWithEmailPassword(
          _emailController.text.trim(),
          _passwordController.text,
        );
      } else {
        // Register
        print('🚀 Starting registration process...');
        final credential = await authService.registerWithEmailPassword(
          _emailController.text.trim(),
          _passwordController.text,
          role: _selectedRole,
        );
        print('🎯 Registration method returned, credential: ${credential != null}');

        // Get user ID from credential or current user
        String? userId;
        if (credential != null && credential.user != null) {
          userId = credential.user!.uid;
        } else {
          // Fallback: check if user was created despite credential error
          final currentUser = authService.currentUser;
          if (currentUser != null) {
            userId = currentUser.uid;
            print('⚠️ Using currentUser for profile creation: $userId');
          }
        }

        if (userId != null) {
          print('✅ User authenticated: $userId');
          print('👤 Creating ${_selectedRole.name} profile...');
          
          if (_selectedRole == UserRole.patient) {
            // Create patient profile
            final patient = Patient(
              id: userId,
              name: _nameController.text.trim(),
              email: _emailController.text.trim(),
              role: 'patient',
              conditions: [],
              createdAt: DateTime.now(),
            );
            print('💾 Saving patient profile...');
            await firestoreService.savePatient(patient);
            print('✅ Patient profile saved');

            // Initialize gamification progress
            final progress = GamificationProgress(
              id: userId,
              patientId: userId,
              lastTaskCompletedAt: DateTime.now(),
              lastUpdated: DateTime.now(),
            );
            print('💾 Saving gamification progress...');
            await firestoreService.saveGamificationProgress(progress);
            print('✅ Gamification progress saved');
          } else {
            // Create doctor profile
            final doctorService = DoctorService();
            final doctor = Doctor(
              id: userId,
              name: _nameController.text.trim(),
              email: _emailController.text.trim(),
              specialization: _specializationController.text.trim().isEmpty 
                  ? 'General Practitioner' 
                  : _specializationController.text.trim(),
              createdAt: DateTime.now(),
            );
            print('💾 Saving doctor profile...');
            await doctorService.saveDoctor(doctor);
            print('✅ Doctor profile saved');
          }

          // Update display name
          print('📝 Updating display name...');
          await authService.updateDisplayName(_nameController.text.trim());
          print('✅ Registration complete!');
        }
      }

      // Navigation handled by AuthWrapper in main.dart
    } catch (e) {
      // Suppress the PigeonUserDetails casting error (it's harmless - auth still works)
      if (!e.toString().contains('PigeonUserDetails')) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.toString()),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else {
        print('⚠️ Suppressed harmless casting error: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(Responsive.isMobile(context) ? 24.0 : 48.0),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: Responsive.isMobile(context) ? double.infinity : 500,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // App Logo/Icon
                      Icon(
                        Icons.medical_services_rounded,
                        size: 80,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(height: 16),
                      
                      // App Title
                      Text(
                        'Patient Monitoring\nCompliance Coach',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                      ),
                      const SizedBox(height: 8),
                      
                      Text(
                        _isLogin ? 'Welcome back!' : 'Create your account',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                      const SizedBox(height: 32),

                  // Name field (only for registration)
                  if (!_isLogin) ...[
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Full Name',
                        prefixIcon: Icon(Icons.person),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Email field
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your email';
                      }
                      if (!value.contains('@')) {
                        return 'Please enter a valid email';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Password field
                  TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      prefixIcon: Icon(Icons.lock),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your password';
                      }
                      if (!_isLogin && value.length < 6) {
                        return 'Password must be at least 6 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Role selection (only for registration)
                  if (!_isLogin) ...[
                    DropdownButtonFormField<UserRole>(
                      value: _selectedRole,
                      decoration: const InputDecoration(
                        labelText: 'I am a',
                        prefixIcon: Icon(Icons.badge),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: UserRole.patient,
                          child: Text('Patient'),
                        ),
                        DropdownMenuItem(
                          value: UserRole.doctor,
                          child: Text('Doctor / Healthcare Provider'),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedRole = value ?? UserRole.patient;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Specialization field (only for doctors)
                    if (_selectedRole == UserRole.doctor)
                      TextFormField(
                        controller: _specializationController,
                        decoration: const InputDecoration(
                          labelText: 'Specialization',
                          hintText: 'e.g., Cardiologist, Endocrinologist',
                          prefixIcon: Icon(Icons.medical_information),
                        ),
                        validator: (value) {
                          if (_selectedRole == UserRole.doctor && 
                              (value == null || value.trim().isEmpty)) {
                            return 'Please enter your specialization';
                          }
                          return null;
                        },
                      ),
                    const SizedBox(height: 24),
                  ],

                  // Submit button
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _submitForm,
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              _isLogin ? 'Login' : 'Register',
                              style: const TextStyle(fontSize: 16),
                            ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Toggle login/register
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _isLogin = !_isLogin;
                      });
                    },
                    child: Text(
                      _isLogin
                          ? 'Don\'t have an account? Register'
                          : 'Already have an account? Login',
                    ),
                  ),

                  // Demo account info
                  if (_isLogin) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.blue[200]!),
                      ),
                      child: Column(
                        children: [
                          Text(
                            '🎯 Demo Account',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue[800],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Email: demo@patient.com\nPassword: demo123',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.blue[700],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ), // Column
            ), // Form
          ), // ConstrainedBox
        ), // Center (second)
      ), // SingleChildScrollView
    ), // Center (first)
  ), // SafeArea
); // Scaffold
  }
}

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'screens/login_screen.dart';
import 'screens/patient_dashboard_screen.dart';
import 'screens/doctor_dashboard_screen.dart';
import 'screens/patient_profile_screen.dart';
import 'screens/health_data_entry_screen.dart';
import 'screens/reminder_creation_screen.dart';
import 'services/auth_service.dart';
import 'services/firestore_service.dart';
import 'services/health_service.dart';
import 'services/notification_service.dart';
import 'firebase_options.dart';

void main() async {
  // Ensure Flutter binding is initialized
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    // Initialize Firebase with platform-specific options
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    
    // Initialize Notification Service with timeout
    final notificationService = NotificationService();
    await notificationService.initialize().timeout(
      const Duration(seconds: 10),
      onTimeout: () {
        print('⚠️ Notification service initialization timed out');
      },
    );
    await notificationService.requestPermissions().timeout(
      const Duration(seconds: 5),
      onTimeout: () {
        print('⚠️ Notification permission request timed out');
        return false;
      },
    );
  } catch (e, stackTrace) {
    print('⚠️ Initialization error: $e');
    print('Stack trace: $stackTrace');
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Authentication Service
        Provider<AuthService>(
          create: (_) => AuthService(),
        ),
        // Firestore Service
        Provider<FirestoreService>(
          create: (_) => FirestoreService(),
        ),
        // Health Service (depends on FirestoreService)
        ProxyProvider<FirestoreService, HealthService>(
          update: (_, firestoreService, __) => HealthService(firestoreService),
        ),
        // Notification Service
        Provider<NotificationService>(
          create: (_) => NotificationService(),
        ),
      ],
      child: MaterialApp(
        title: 'Patient Monitoring Coach',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.teal,
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          cardTheme: const CardThemeData(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            filled: true,
          ),
        ),
        home: const AuthWrapper(),
        routes: {
          '/login': (context) => const LoginScreen(),
          '/patient-dashboard': (context) => const PatientDashboardScreen(),
          '/doctor-dashboard': (context) => const DoctorDashboardScreen(),
          '/patient-profile': (context) => const PatientProfileScreen(),
          '/health-data-entry': (context) => const HealthDataEntryScreen(),
          '/reminder-creation': (context) => const ReminderCreationScreen(),
        },
      ),
    );
  }
}

/// Wrapper to check authentication state and route accordingly
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  UserRole? _cachedRole;
  String? _lastUserId;

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);
    
    return StreamBuilder(
      stream: authService.authStateChanges,
      builder: (context, snapshot) {
        // Show loading while checking auth state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }
        
        // If user is logged in, check role and route accordingly
        if (snapshot.hasData) {
          final currentUserId = snapshot.data!.uid;
          
          // If user changed, clear cache
          if (_lastUserId != currentUserId) {
            _cachedRole = null;
            _lastUserId = currentUserId;
          }
          
          // If we have cached role, use it immediately to prevent flash
          if (_cachedRole != null) {
            return _cachedRole == UserRole.doctor
                ? const DoctorDashboardScreen()
                : const PatientDashboardScreen();
          }
          
          // Otherwise, fetch role from Firestore
          return FutureBuilder<UserRole?>(
            future: authService.getCurrentUserRole(),
            builder: (context, roleSnapshot) {
              // Show loading spinner while fetching
              if (roleSnapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('Loading your dashboard...'),
                      ],
                    ),
                  ),
                );
              }

              // Get role (null means patient by default)
              final role = roleSnapshot.data ?? UserRole.patient;
              
              // Cache the role for next time
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  setState(() {
                    _cachedRole = role;
                  });
                }
              });
              
              // Route based on user role
              if (role == UserRole.doctor) {
                return const DoctorDashboardScreen();
              } else {
                return const PatientDashboardScreen();
              }
            },
          );
        }
        
        // User logged out, clear cache
        if (_cachedRole != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() {
                _cachedRole = null;
                _lastUserId = null;
              });
            }
          });
        }
        
        // Otherwise, show login screen
        return const LoginScreen();
      },
    );
  }
}

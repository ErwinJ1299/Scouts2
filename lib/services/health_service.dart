// TEMPORARY: health package disabled due to v1 embedding incompatibility
// Will be replaced with health_connect or alternative solution in future update
import '../models/reading.dart';
import 'firestore_service.dart';

/// Service for integrating with wearable devices via Google Fit / Apple HealthKit
/// TEMPORARY: Placeholder implementation until health package is updated for Flutter v2 embedding
/// 
/// NOTE: This is a stub implementation. The full wearable integration is documented
/// in WEARABLE_INTEGRATION.md and will be implemented once the health package is updated.
class HealthService {
  final FirestoreService _firestoreService;

  HealthService(this._firestoreService);

  /// Request permissions to access health data
  /// TEMPORARY: Returns false until health package is updated
  Future<bool> requestAuthorization() async {
    print('⚠️ Health authorization - placeholder implementation');
    print('Waiting for health package update for Flutter v2 embedding compatibility');
    return false;
  }

  /// Check if we have permission to access health data
  /// TEMPORARY: Returns false until health package is updated
  Future<bool> hasPermissions() async {
    return false;
  }

  /// Fetch today's health data
  /// TEMPORARY: Returns empty map until health package is updated
  Future<Map<String, dynamic>> fetchTodayData() async {
    return {};
  }

  /// Fetch health data for a specific date range
  /// TEMPORARY: Returns empty map until health package is updated
  Future<Map<String, dynamic>> fetchHealthData(
    DateTime startDate,
    DateTime endDate,
  ) async {
    return {};
  }

  /// Sync health data to Firestore
  /// TEMPORARY: Returns false until health package is updated
  Future<bool> syncToFirestore(String patientId) async {
    print('⚠️ Health sync - placeholder implementation');
    print('Wearable integration will be available after health package update');
    return false;
  }

  /// Get health summary for the last N days
  /// TEMPORARY: Returns empty list until health package is updated
  Future<List<Map<String, dynamic>>> getHealthSummary(int days) async {
    return [];
  }

  /// Setup periodic sync (e.g., every hour)
  /// TEMPORARY: No-op until health package is updated
  Future<void> setupPeriodicSync(
    String patientId, {
    Duration interval = const Duration(hours: 1),
  }) async {
    // Placeholder - no operation
  }

  /// Get step count for a specific date
  /// TEMPORARY: Returns null until health package is updated
  Future<int?> getStepsForDate(DateTime date) async {
    return null;
  }

  /// Check if device supports health data
  /// TEMPORARY: Returns false until health package is updated
  static Future<bool> isHealthDataAvailable() async {
    return false;
  }
}

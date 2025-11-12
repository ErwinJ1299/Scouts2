import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/health_service.dart';
import '../services/auth_service.dart';

class WearableSyncScreen extends StatefulWidget {
  const WearableSyncScreen({super.key});

  @override
  State<WearableSyncScreen> createState() => _WearableSyncScreenState();
}

class _WearableSyncScreenState extends State<WearableSyncScreen> {
  bool _isLoading = false;
  bool _hasPermission = false;
  DateTime? _lastSyncTime;
  Map<String, dynamic>? _latestData;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    final healthService = context.read<HealthService>();
    final hasPerms = await healthService.hasPermissions();
    
    setState(() {
      _hasPermission = hasPerms;
    });
  }

  Future<void> _requestPermissions() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final healthService = context.read<HealthService>();
      final authorized = await healthService.requestAuthorization();
      
      setState(() {
        _hasPermission = authorized;
        _isLoading = false;
        
        if (!authorized) {
          _errorMessage = 'Health data access was denied. Please enable it in your device settings.';
        }
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Error requesting permissions: $e';
      });
    }
  }

  Future<void> _syncNow() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final healthService = context.read<HealthService>();
      final authService = context.read<AuthService>();
      final userId = authService.currentUser?.uid;

      if (userId == null) {
        setState(() {
          _errorMessage = 'No user logged in';
          _isLoading = false;
        });
        return;
      }

      // Fetch latest data
      final data = await healthService.fetchTodayData();
      
      // Sync to Firestore
      final success = await healthService.syncToFirestore(userId);
      
      setState(() {
        _latestData = data;
        _lastSyncTime = DateTime.now();
        _isLoading = false;
        
        if (!success) {
          _errorMessage = 'Sync completed but no data was available';
        }
      });

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Health data synced successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Error syncing data: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Wearable Sync'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                _hasPermission ? Icons.check_circle : Icons.warning,
                                color: _hasPermission ? Colors.green : Colors.orange,
                                size: 32,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _hasPermission 
                                          ? 'Connected' 
                                          : 'Not Connected',
                                      style: Theme.of(context).textTheme.titleLarge,
                                    ),
                                    Text(
                                      _hasPermission
                                          ? 'Your wearable is connected'
                                          : 'Connect your wearable to sync health data',
                                      style: Theme.of(context).textTheme.bodyMedium,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (_lastSyncTime != null) ...[
                            const SizedBox(height: 12),
                            Text(
                              'Last synced: ${_formatTime(_lastSyncTime!)}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Error Message
                  if (_errorMessage != null) ...[
                    Card(
                      color: Colors.red.shade50,
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline, color: Colors.red),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _errorMessage!,
                                style: const TextStyle(color: Colors.red),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Action Buttons
                  if (!_hasPermission)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _requestPermissions,
                        icon: const Icon(Icons.link),
                        label: const Text('Connect Wearable'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).colorScheme.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    )
                  else ...[
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _syncNow,
                        icon: const Icon(Icons.sync),
                        label: const Text('Sync Now'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).colorScheme.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _requestPermissions,
                        icon: const Icon(Icons.settings),
                        label: const Text('Manage Permissions'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  // Latest Data Preview
                  if (_latestData != null && _latestData!.isNotEmpty) ...[
                    Text(
                      'Latest Health Data',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    _buildDataGrid(),
                  ] else if (_hasPermission) ...[
                    Text(
                      'Supported Data Types',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    _buildSupportedDataTypes(),
                  ],

                  const SizedBox(height: 24),

                  // Information Section
                  Card(
                    color: Colors.blue.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.info_outline, color: Colors.blue.shade700),
                              const SizedBox(width: 8),
                              Text(
                                'How it works',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: Colors.blue.shade700,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            '• Connect your smartwatch or fitness tracker\n'
                            '• Data syncs automatically from Google Fit or Apple Health\n'
                            '• Track steps, heart rate, blood pressure, and more\n'
                            '• All data is securely stored and encrypted',
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildDataGrid() {
    final items = <Widget>[];
    
    if (_latestData!['steps'] != null) {
      items.add(_buildDataCard('Steps', '${_latestData!['steps']}', Icons.directions_walk));
    }
    if (_latestData!['heartRate'] != null) {
      items.add(_buildDataCard('Heart Rate', '${_latestData!['heartRate']!.toStringAsFixed(0)} bpm', Icons.favorite));
    }
    if (_latestData!['glucose'] != null) {
      items.add(_buildDataCard('Glucose', '${_latestData!['glucose']!.toStringAsFixed(0)} mg/dL', Icons.bloodtype));
    }
    if (_latestData!['bpSystolic'] != null && _latestData!['bpDiastolic'] != null) {
      items.add(_buildDataCard('Blood Pressure', '${_latestData!['bpSystolic']}/${_latestData!['bpDiastolic']}', Icons.favorite_border));
    }
    if (_latestData!['weight'] != null) {
      items.add(_buildDataCard('Weight', '${_latestData!['weight']!.toStringAsFixed(1)} kg', Icons.monitor_weight));
    }
    
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: items,
    );
  }

  Widget _buildDataCard(String label, String value, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSupportedDataTypes() {
    final dataTypes = [
      {'icon': Icons.directions_walk, 'label': 'Steps'},
      {'icon': Icons.favorite, 'label': 'Heart Rate'},
      {'icon': Icons.bloodtype, 'label': 'Blood Glucose'},
      {'icon': Icons.favorite_border, 'label': 'Blood Pressure'},
      {'icon': Icons.monitor_weight, 'label': 'Weight'},
      {'icon': Icons.local_fire_department, 'label': 'Calories'},
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: dataTypes.map((type) => Chip(
        avatar: Icon(type['icon'] as IconData, size: 18),
        label: Text(type['label'] as String),
      )).toList(),
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);
    
    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} min ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hr ago';
    } else {
      return '${difference.inDays} days ago';
    }
  }
}

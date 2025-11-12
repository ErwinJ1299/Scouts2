import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../models/patient.dart';
import '../models/reading.dart';

class HealthDataEntryScreen extends StatefulWidget {
  const HealthDataEntryScreen({super.key});

  @override
  State<HealthDataEntryScreen> createState() => _HealthDataEntryScreenState();
}

class _HealthDataEntryScreenState extends State<HealthDataEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _isSaving = false;
  Patient? _patient;

  // Form controllers
  final _glucoseController = TextEditingController();
  final _bpSystolicController = TextEditingController();
  final _bpDiastolicController = TextEditingController();
  final _stepsController = TextEditingController();
  final _heartRateController = TextEditingController();
  final _weightController = TextEditingController();

  // Date/time and source
  DateTime _selectedDateTime = DateTime.now();
  String _selectedSource = 'manual';

  // Validation states
  Map<String, String> _validationWarnings = {};

  @override
  void initState() {
    super.initState();
    _loadPatientProfile();
  }

  @override
  void dispose() {
    _glucoseController.dispose();
    _bpSystolicController.dispose();
    _bpDiastolicController.dispose();
    _stepsController.dispose();
    _heartRateController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  Future<void> _loadPatientProfile() async {
    setState(() => _isLoading = true);

    try {
      final authService = context.read<AuthService>();
      final firestoreService = context.read<FirestoreService>();
      final userId = authService.currentUser?.uid;

      if (userId != null) {
        final patient = await firestoreService.getPatient(userId);
        setState(() => _patient = patient);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading profile: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _selectDateTime() async {
    // Date picker
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
      helpText: 'Select Date',
    );

    if (pickedDate != null && mounted) {
      // Time picker
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
        helpText: 'Select Time',
      );

      if (pickedTime != null) {
        setState(() {
          _selectedDateTime = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
        });
      }
    }
  }

  void _validateAgainstTargets() {
    if (_patient == null) return;

    final warnings = <String, String>{};

    // Validate Glucose
    if (_glucoseController.text.isNotEmpty) {
      final glucose = int.tryParse(_glucoseController.text);
      if (glucose != null) {
        if (_patient!.targetGlucoseMin != null &&
            glucose < _patient!.targetGlucoseMin!) {
          warnings['glucose'] = 'Below target range';
        } else if (_patient!.targetGlucoseMax != null &&
            glucose > _patient!.targetGlucoseMax!) {
          warnings['glucose'] = 'Above target range';
        }
      }
    }

    // Validate Blood Pressure using configured ranges (fallback to legacy values)
    if (_bpSystolicController.text.isNotEmpty) {
      final systolic = int.tryParse(_bpSystolicController.text);
      if (systolic != null && _patient != null) {
        final min = _patient!.targetBpSystolicMin ?? _patient!.targetBpSystolic;
        final max = _patient!.targetBpSystolicMax ?? _patient!.targetBpSystolic;
        if (min != null && max != null) {
          if (systolic > max) {
            warnings['bp_systolic'] = 'High systolic pressure';
          } else if (systolic < min) {
            warnings['bp_systolic'] = 'Low systolic pressure';
          }
        }
      }
    }

    if (_bpDiastolicController.text.isNotEmpty) {
      final diastolic = int.tryParse(_bpDiastolicController.text);
      if (diastolic != null && _patient != null) {
        final min = _patient!.targetBpDiastolicMin ?? _patient!.targetBpDiastolic;
        final max = _patient!.targetBpDiastolicMax ?? _patient!.targetBpDiastolic;
        if (min != null && max != null) {
          if (diastolic > max) {
            warnings['bp_diastolic'] = 'High diastolic pressure';
          } else if (diastolic < min) {
            warnings['bp_diastolic'] = 'Low diastolic pressure';
          }
        }
      }
    }

    // Validate Weight
    if (_weightController.text.isNotEmpty) {
      final weight = double.tryParse(_weightController.text);
      if (weight != null && _patient!.targetWeight != null) {
        final diff = (weight - _patient!.targetWeight!).abs();
        if (diff > 10) {
          warnings['weight'] = 'Far from target weight';
        }
      }
    }

    // Validate Heart Rate (general ranges)
    if (_heartRateController.text.isNotEmpty) {
      final hr = int.tryParse(_heartRateController.text);
      if (hr != null) {
        if (hr < 60) {
          warnings['heart_rate'] = 'Below normal range';
        } else if (hr > 100) {
          warnings['heart_rate'] = 'Above normal range';
        }
      }
    }

    setState(() => _validationWarnings = warnings);
  }

  Color _getValidationColor(String field) {
    if (_validationWarnings.containsKey(field)) {
      return Colors.orange;
    }
    return Colors.green;
  }

  String _formatBpTargetLabel(Patient patient) {
    final sysMin = patient.targetBpSystolicMin;
    final sysMax = patient.targetBpSystolicMax;
    final diaMin = patient.targetBpDiastolicMin;
    final diaMax = patient.targetBpDiastolicMax;

    if (sysMin != null && sysMax != null && diaMin != null && diaMax != null) {
      return 'Target: ${sysMin}-${sysMax} / ${diaMin}-${diaMax} mmHg';
    }
    if (patient.targetBpSystolic != null && patient.targetBpDiastolic != null) {
      return 'Target: ${patient.targetBpSystolic}/${patient.targetBpDiastolic} mmHg';
    }
    return 'Target: Not set';
  }

  IconData _getValidationIcon(String field) {
    if (_validationWarnings.containsKey(field)) {
      return Icons.warning;
    }
    return Icons.check_circle;
  }

  Future<void> _saveReading() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Check if at least one field is filled
    if (_glucoseController.text.isEmpty &&
        _bpSystolicController.text.isEmpty &&
        _bpDiastolicController.text.isEmpty &&
        _stepsController.text.isEmpty &&
        _heartRateController.text.isEmpty &&
        _weightController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter at least one health reading'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final authService = context.read<AuthService>();
      final firestoreService = context.read<FirestoreService>();
      final userId = authService.currentUser?.uid;

      if (userId == null) {
        throw Exception('User not authenticated');
      }

      // Parse values (null if empty)
      final glucose = _glucoseController.text.isNotEmpty
          ? double.tryParse(_glucoseController.text)
          : null;
      final bpSystolic = _bpSystolicController.text.isNotEmpty
          ? int.tryParse(_bpSystolicController.text)
          : null;
      final bpDiastolic = _bpDiastolicController.text.isNotEmpty
          ? int.tryParse(_bpDiastolicController.text)
          : null;
      final steps = _stepsController.text.isNotEmpty
          ? int.tryParse(_stepsController.text)
          : null;
      final heartRate = _heartRateController.text.isNotEmpty
          ? double.tryParse(_heartRateController.text)
          : null;
      final weight = _weightController.text.isNotEmpty
          ? double.tryParse(_weightController.text)
          : null;

      // Create reading
      final reading = Reading(
        id: '', // Firestore will generate
        patientId: userId,
        createdAt: _selectedDateTime,
        source: _selectedSource,
        glucose: glucose,
        bpSystolic: bpSystolic,
        bpDiastolic: bpDiastolic,
        steps: steps,
        heartRate: heartRate,
        weight: weight,
      );

      await firestoreService.addReading(reading);

      // Award points for logging health data (this also updates streak)
      await firestoreService.awardPoints(userId, 10);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Health data saved successfully! +10 points 🎉'),
            backgroundColor: Colors.green,
          ),
        );

        // Clear form and reset
        _glucoseController.clear();
        _bpSystolicController.clear();
        _bpDiastolicController.clear();
        _stepsController.clear();
        _heartRateController.clear();
        _weightController.clear();
        setState(() {
          _selectedDateTime = DateTime.now();
          _validationWarnings = {};
        });

        // Optional: Navigate back to dashboard
        // Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving data: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Log Health Data'),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Log Health Data'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'View Target Goals',
            onPressed: () {
              _showTargetGoalsDialog();
            },
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Date/Time and Source Selection Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Entry Details',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 16),

                      // Date/Time Selection
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.calendar_today),
                        title: const Text('Date & Time'),
                        subtitle: Text(
                          DateFormat('MMM dd, yyyy • hh:mm a')
                              .format(_selectedDateTime),
                        ),
                        trailing: const Icon(Icons.edit),
                        onTap: _selectDateTime,
                      ),
                      const Divider(),

                      // Source Selection
                      const SizedBox(height: 8),
                      Text(
                        'Data Source',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 12,
                        children: [
                          ChoiceChip(
                            label: const Text('Manual Entry'),
                            avatar: const Icon(Icons.edit, size: 18),
                            selected: _selectedSource == 'manual',
                            onSelected: (selected) {
                              setState(() => _selectedSource = 'manual');
                            },
                          ),
                          ChoiceChip(
                            label: const Text('Wearable'),
                            avatar: const Icon(Icons.watch, size: 18),
                            selected: _selectedSource == 'wearable',
                            onSelected: (selected) {
                              setState(() => _selectedSource = 'wearable');
                            },
                          ),
                          ChoiceChip(
                            label: const Text('IoT Device'),
                            avatar: const Icon(Icons.devices, size: 18),
                            selected: _selectedSource == 'iot',
                            onSelected: (selected) {
                              setState(() => _selectedSource = 'iot');
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Health Metrics Section
              Text(
                'Health Metrics',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Enter your health readings below. All fields are optional.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
              ),
              const SizedBox(height: 16),

              // Blood Glucose
              _buildHealthMetricCard(
                title: 'Blood Glucose',
                icon: Icons.water_drop,
                iconColor: Colors.blue,
                controller: _glucoseController,
                unit: 'mg/dL',
                hint: 'e.g., 120',
                validationField: 'glucose',
                targetInfo: _patient?.targetGlucoseMin != null
                    ? 'Target: ${_patient!.targetGlucoseMin}-${_patient!.targetGlucoseMax} mg/dL'
                    : null,
              ),
              const SizedBox(height: 16),

              // Blood Pressure
              _buildBloodPressureCard(),
              const SizedBox(height: 16),

              // Heart Rate
              _buildHealthMetricCard(
                title: 'Heart Rate',
                icon: Icons.favorite,
                iconColor: Colors.red,
                controller: _heartRateController,
                unit: 'bpm',
                hint: 'e.g., 72',
                validationField: 'heart_rate',
                targetInfo: 'Normal: 60-100 bpm',
              ),
              const SizedBox(height: 16),

              // Steps
              _buildHealthMetricCard(
                title: 'Steps',
                icon: Icons.directions_walk,
                iconColor: Colors.green,
                controller: _stepsController,
                unit: 'steps',
                hint: 'e.g., 8000',
                validationField: 'steps',
                targetInfo: 'Goal: 10,000 steps/day',
              ),
              const SizedBox(height: 16),

              // Weight
              _buildHealthMetricCard(
                title: 'Weight',
                icon: Icons.monitor_weight,
                iconColor: Colors.purple,
                controller: _weightController,
                unit: 'kg',
                hint: 'e.g., 75.5',
                validationField: 'weight',
                targetInfo: _patient?.targetWeight != null
                    ? 'Target: ${_patient!.targetWeight} kg'
                    : null,
                isDecimal: true,
              ),
              const SizedBox(height: 32),

              // Save Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _saveReading,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Colors.white,
                  ),
                  icon: _isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save),
                  label: Text(
                    _isSaving ? 'Saving...' : 'Save Reading (+10 points)',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Info text
              Center(
                child: Text(
                  'Earn points for consistent logging! 🎯',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHealthMetricCard({
    required String title,
    required IconData icon,
    required Color iconColor,
    required TextEditingController controller,
    required String unit,
    required String hint,
    required String validationField,
    String? targetInfo,
    bool isDecimal = false,
  }) {
    final hasWarning = _validationWarnings.containsKey(validationField);

    return Card(
      elevation: hasWarning ? 2 : 1,
      color: hasWarning ? Colors.orange[50] : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: iconColor.withOpacity(0.1),
                  child: Icon(icon, color: iconColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      if (targetInfo != null)
                        Text(
                          targetInfo,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.grey[600],
                              ),
                        ),
                    ],
                  ),
                ),
                if (controller.text.isNotEmpty)
                  Icon(
                    _getValidationIcon(validationField),
                    color: _getValidationColor(validationField),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: controller,
              keyboardType: TextInputType.numberWithOptions(decimal: isDecimal),
              inputFormatters: [
                if (isDecimal)
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))
                else
                  FilteringTextInputFormatter.digitsOnly,
              ],
              decoration: InputDecoration(
                hintText: hint,
                suffixText: unit,
                border: const OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
              ),
              onChanged: (value) {
                _validateAgainstTargets();
              },
            ),
            if (hasWarning) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.warning, size: 16, color: Colors.orange[700]),
                  const SizedBox(width: 4),
                  Text(
                    _validationWarnings[validationField]!,
                    style: TextStyle(
                      color: Colors.orange[700],
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBloodPressureCard() {
    final hasSystolicWarning = _validationWarnings.containsKey('bp_systolic');
    final hasDiastolicWarning = _validationWarnings.containsKey('bp_diastolic');
    final hasWarning = hasSystolicWarning || hasDiastolicWarning;

    return Card(
      elevation: hasWarning ? 2 : 1,
      color: hasWarning ? Colors.orange[50] : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.pink.withOpacity(0.1),
                  child: const Icon(Icons.favorite, color: Colors.pink),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Blood Pressure',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      if (_patient != null)
                        Text(
                          _formatBpTargetLabel(_patient!),
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.grey[600],
                              ),
                        ),
                    ],
                  ),
                ),
                if (_bpSystolicController.text.isNotEmpty ||
                    _bpDiastolicController.text.isNotEmpty)
                  Icon(
                    hasWarning ? Icons.warning : Icons.check_circle,
                    color: hasWarning ? Colors.orange : Colors.green,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _bpSystolicController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'Systolic',
                      hintText: '120',
                      suffixText: 'mmHg',
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    onChanged: (value) {
                      _validateAgainstTargets();
                    },
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    '/',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  child: TextFormField(
                    controller: _bpDiastolicController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'Diastolic',
                      hintText: '80',
                      suffixText: 'mmHg',
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    onChanged: (value) {
                      _validateAgainstTargets();
                    },
                  ),
                ),
              ],
            ),
            if (hasWarning) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.warning, size: 16, color: Colors.orange[700]),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      hasSystolicWarning
                          ? _validationWarnings['bp_systolic']!
                          : _validationWarnings['bp_diastolic']!,
                      style: TextStyle(
                        color: Colors.orange[700],
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showTargetGoalsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Your Target Goals'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_patient?.targetGlucoseMin != null) ...[
                _buildTargetItem(
                  'Blood Glucose',
                  '${_patient!.targetGlucoseMin}-${_patient!.targetGlucoseMax} mg/dL',
                  Icons.water_drop,
                  Colors.blue,
                ),
                const Divider(),
              ],
              if (_patient != null) ...[
                _buildTargetItem(
                  'Blood Pressure',
                  _formatBpTargetLabel(_patient!),
                  Icons.favorite,
                  Colors.pink,
                ),
                const Divider(),
              ],
              if (_patient?.targetWeight != null) ...[
                _buildTargetItem(
                  'Weight',
                  '${_patient!.targetWeight} kg',
                  Icons.monitor_weight,
                  Colors.purple,
                ),
                const Divider(),
              ],
              _buildTargetItem(
                'Heart Rate',
                '60-100 bpm (normal range)',
                Icons.favorite,
                Colors.red,
              ),
              const Divider(),
              _buildTargetItem(
                'Daily Steps',
                '10,000 steps',
                Icons.directions_walk,
                Colors.green,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildTargetItem(
      String title, String value, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

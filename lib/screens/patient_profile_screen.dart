import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../models/patient.dart';

class PatientProfileScreen extends StatefulWidget {
  final bool isFirstTime; // True if creating profile for first time

  const PatientProfileScreen({
    super.key,
    this.isFirstTime = false,
  });

  @override
  State<PatientProfileScreen> createState() => _PatientProfileScreenState();
}

class _PatientProfileScreenState extends State<PatientProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _isSaving = false;

  // Form controllers
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _dobController = TextEditingController();
  final _bpSystolicMinController = TextEditingController();
  final _bpSystolicMaxController = TextEditingController();
  final _bpDiastolicMinController = TextEditingController();
  final _bpDiastolicMaxController = TextEditingController();
  final _glucoseMinController = TextEditingController();
  final _glucoseMaxController = TextEditingController();
  final _weightGoalController = TextEditingController();

  // Form values
  String _selectedGender = 'Male';
  DateTime? _dateOfBirth;
  final List<String> _selectedConditions = [];

  // Available health conditions
  final List<String> _availableConditions = [
    'Diabetes',
    'Hypertension',
    'Heart Disease',
    'Asthma',
    'Arthritis',
    'Obesity',
    'High Cholesterol',
    'Kidney Disease',
    'Thyroid Issues',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    if (!widget.isFirstTime) {
      _loadExistingProfile();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _dobController.dispose();
    _bpSystolicMinController.dispose();
    _bpSystolicMaxController.dispose();
    _bpDiastolicMinController.dispose();
    _bpDiastolicMaxController.dispose();
    _glucoseMinController.dispose();
    _glucoseMaxController.dispose();
    _weightGoalController.dispose();
    super.dispose();
  }

  Future<void> _loadExistingProfile() async {
    setState(() => _isLoading = true);

    try {
      final authService = context.read<AuthService>();
      final firestoreService = context.read<FirestoreService>();
      final userId = authService.currentUser?.uid;

      if (userId != null) {
        final patient = await firestoreService.getPatient(userId);
        if (patient != null) {
          _nameController.text = patient.name;
          _selectedGender = patient.gender ?? 'Male';
          _dateOfBirth = patient.dateOfBirth;
          
          // Update DOB display
          if (_dateOfBirth != null) {
            _dobController.text = DateFormat('MMM dd, yyyy').format(_dateOfBirth!);
          }
          
          // Update age display
          if (patient.age != null) {
            _ageController.text = patient.age.toString();
          }
          
          _selectedConditions.addAll(patient.conditions);

          // Load target goals
          // Load BP target ranges (fallback to legacy single values)
          if (patient.targetBpSystolicMin != null) {
            _bpSystolicMinController.text = patient.targetBpSystolicMin.toString();
          } else if (patient.targetBpSystolic != null) {
            _bpSystolicMinController.text = patient.targetBpSystolic.toString();
          }
          if (patient.targetBpSystolicMax != null) {
            _bpSystolicMaxController.text = patient.targetBpSystolicMax.toString();
          } else if (patient.targetBpSystolic != null) {
            _bpSystolicMaxController.text = patient.targetBpSystolic.toString();
          }
          if (patient.targetBpDiastolicMin != null) {
            _bpDiastolicMinController.text = patient.targetBpDiastolicMin.toString();
          } else if (patient.targetBpDiastolic != null) {
            _bpDiastolicMinController.text = patient.targetBpDiastolic.toString();
          }
          if (patient.targetBpDiastolicMax != null) {
            _bpDiastolicMaxController.text = patient.targetBpDiastolicMax.toString();
          } else if (patient.targetBpDiastolic != null) {
            _bpDiastolicMaxController.text = patient.targetBpDiastolic.toString();
          }
          if (patient.targetGlucoseMin != null) {
            _glucoseMinController.text = patient.targetGlucoseMin.toString();
          }
          if (patient.targetGlucoseMax != null) {
            _glucoseMaxController.text = patient.targetGlucoseMax.toString();
          }
          if (patient.targetWeight != null) {
            _weightGoalController.text = patient.targetWeight.toString();
          }
        }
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

  Future<void> _selectDateOfBirth() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? DateTime(1990, 1, 1),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      helpText: 'Select your date of birth',
    );

    if (picked != null) {
      setState(() {
        _dateOfBirth = picked;
        _dobController.text = DateFormat('MMM dd, yyyy').format(picked);
        // Calculate age
        final age = DateTime.now().year - picked.year;
        _ageController.text = age.toString();
      });
    }
  }

  void _toggleCondition(String condition) {
    setState(() {
      if (_selectedConditions.contains(condition)) {
        _selectedConditions.remove(condition);
      } else {
        _selectedConditions.add(condition);
      }
    });
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedConditions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one health condition'),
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
      final email = authService.currentUser?.email;

      if (userId == null || email == null) {
        throw Exception('User not authenticated');
      }

      // Calculate age from date of birth
      int? calculatedAge;
      if (_dateOfBirth != null) {
        final today = DateTime.now();
        calculatedAge = today.year - _dateOfBirth!.year;
        if (today.month < _dateOfBirth!.month ||
            (today.month == _dateOfBirth!.month &&
                today.day < _dateOfBirth!.day)) {
          calculatedAge--;
        }
      }

    // Parse BP target ranges
    int? bpSysMin = _bpSystolicMinController.text.isNotEmpty
      ? int.tryParse(_bpSystolicMinController.text)
      : null;
    int? bpSysMax = _bpSystolicMaxController.text.isNotEmpty
      ? int.tryParse(_bpSystolicMaxController.text)
      : null;
    int? bpDiaMin = _bpDiastolicMinController.text.isNotEmpty
      ? int.tryParse(_bpDiastolicMinController.text)
      : null;
    int? bpDiaMax = _bpDiastolicMaxController.text.isNotEmpty
      ? int.tryParse(_bpDiastolicMaxController.text)
      : null;

    // Normalize ranges if max < min
    if (bpSysMin != null && bpSysMax != null && bpSysMax < bpSysMin) {
    final tmp = bpSysMin; bpSysMin = bpSysMax; bpSysMax = tmp;
    }
    if (bpDiaMin != null && bpDiaMax != null && bpDiaMax < bpDiaMin) {
    final tmp = bpDiaMin; bpDiaMin = bpDiaMax; bpDiaMax = tmp;
    }
      int? targetGlucoseMin = _glucoseMinController.text.isNotEmpty
          ? int.tryParse(_glucoseMinController.text)
          : null;
      int? targetGlucoseMax = _glucoseMaxController.text.isNotEmpty
          ? int.tryParse(_glucoseMaxController.text)
          : null;
      double? targetWeight = _weightGoalController.text.isNotEmpty
          ? double.tryParse(_weightGoalController.text)
          : null;

      // Create or update patient profile with all fields
      final patient = Patient(
        id: userId,
        name: _nameController.text.trim(),
        email: email,
        role: 'patient',
        conditions: _selectedConditions,
        points: 0,
        streak: 0,
        createdAt: DateTime.now(),
        gender: _selectedGender,
        dateOfBirth: _dateOfBirth,
        age: calculatedAge,
    // Legacy single values set to midpoint for compatibility
    targetBpSystolic: (bpSysMin != null && bpSysMax != null)
      ? ((bpSysMin + bpSysMax) / 2).round()
      : bpSysMin ?? bpSysMax,
    targetBpDiastolic: (bpDiaMin != null && bpDiaMax != null)
      ? ((bpDiaMin + bpDiaMax) / 2).round()
      : bpDiaMin ?? bpDiaMax,
    // New range fields
    targetBpSystolicMin: bpSysMin,
    targetBpSystolicMax: bpSysMax,
    targetBpDiastolicMin: bpDiaMin,
    targetBpDiastolicMax: bpDiaMax,
        targetGlucoseMin: targetGlucoseMin,
        targetGlucoseMax: targetGlucoseMax,
        targetWeight: targetWeight,
      );

      await firestoreService.savePatient(patient);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile saved successfully!'),
            backgroundColor: Colors.green,
          ),
        );

        // Navigate to dashboard
        if (widget.isFirstTime) {
          Navigator.of(context).pushReplacementNamed('/patient-dashboard');
        } else {
          Navigator.of(context).pop();
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving profile: $e'),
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
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isFirstTime ? 'Complete Your Profile' : 'Edit Profile'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: !widget.isFirstTime,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.isFirstTime) ...[
                      const Icon(
                        Icons.person_add,
                        size: 64,
                        color: Colors.teal,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Welcome! Let\'s set up your health profile',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'This information helps us provide personalized health monitoring.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                      const SizedBox(height: 24),
                    ],

                    // Basic Information Section
                    _buildSectionTitle('Basic Information'),
                    const SizedBox(height: 12),

                    // Name
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Full Name *',
                        hintText: 'Enter your full name',
                        prefixIcon: Icon(Icons.person),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your name';
                        }
                        if (value.trim().length < 2) {
                          return 'Name must be at least 2 characters';
                        }
                        return null;
                      },
                      textCapitalization: TextCapitalization.words,
                    ),
                    const SizedBox(height: 16),

                    // Gender
                    DropdownButtonFormField<String>(
                      value: _selectedGender,
                      decoration: const InputDecoration(
                        labelText: 'Gender *',
                        prefixIcon: Icon(Icons.wc),
                      ),
                      items: ['Male', 'Female', 'Other'].map((gender) {
                        return DropdownMenuItem(
                          value: gender,
                          child: Text(gender),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() => _selectedGender = value!);
                      },
                    ),
                    const SizedBox(height: 16),

                    // Date of Birth
                    TextFormField(
                      controller: _dobController,
                      decoration: const InputDecoration(
                        labelText: 'Date of Birth *',
                        hintText: 'Select your date of birth',
                        prefixIcon: Icon(Icons.cake),
                        suffixIcon: Icon(Icons.calendar_today),
                      ),
                      readOnly: true,
                      onTap: _selectDateOfBirth,
                      validator: (value) {
                        if (_dateOfBirth == null) {
                          return 'Please select your date of birth';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Age (auto-calculated)
                    TextFormField(
                      controller: _ageController,
                      decoration: const InputDecoration(
                        labelText: 'Age',
                        hintText: 'Calculated from DOB',
                        prefixIcon: Icon(Icons.numbers),
                      ),
                      readOnly: true,
                      enabled: false,
                    ),
                    const SizedBox(height: 32),

                    // Health Conditions Section
                    _buildSectionTitle('Health Conditions'),
                    const SizedBox(height: 8),
                    Text(
                      'Select all that apply to you',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                    ),
                    const SizedBox(height: 12),

                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _availableConditions.map((condition) {
                        final isSelected = _selectedConditions.contains(condition);
                        return FilterChip(
                          label: Text(condition),
                          selected: isSelected,
                          onSelected: (_) => _toggleCondition(condition),
                          selectedColor: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                          checkmarkColor: Theme.of(context).colorScheme.primary,
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 32),

                    // Target Goals Section
                    _buildSectionTitle('Health Target Goals'),
                    const SizedBox(height: 8),
                    Text(
                      'Set your target ranges for monitoring',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                    ),
                    const SizedBox(height: 12),

                    // Blood Pressure Range
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.favorite, color: Colors.red),
                                const SizedBox(width: 8),
                                Text(
                                  'Blood Pressure Range (mmHg)',
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _bpSystolicMinController,
                                    decoration: const InputDecoration(
                                      labelText: 'Systolic Min',
                                      hintText: '90',
                                    ),
                                    keyboardType: TextInputType.number,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Text('-'),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: TextFormField(
                                    controller: _bpSystolicMaxController,
                                    decoration: const InputDecoration(
                                      labelText: 'Systolic Max',
                                      hintText: '120',
                                    ),
                                    keyboardType: TextInputType.number,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _bpDiastolicMinController,
                                    decoration: const InputDecoration(
                                      labelText: 'Diastolic Min',
                                      hintText: '60',
                                    ),
                                    keyboardType: TextInputType.number,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Text('-'),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: TextFormField(
                                    controller: _bpDiastolicMaxController,
                                    decoration: const InputDecoration(
                                      labelText: 'Diastolic Max',
                                      hintText: '80',
                                    ),
                                    keyboardType: TextInputType.number,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Glucose Range
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.bloodtype, color: Colors.blue),
                                const SizedBox(width: 8),
                                Text(
                                  'Glucose Range (mg/dL)',
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _glucoseMinController,
                                    decoration: const InputDecoration(
                                      labelText: 'Minimum',
                                      hintText: '70',
                                    ),
                                    keyboardType: TextInputType.number,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Text('-'),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: TextFormField(
                                    controller: _glucoseMaxController,
                                    decoration: const InputDecoration(
                                      labelText: 'Maximum',
                                      hintText: '140',
                                    ),
                                    keyboardType: TextInputType.number,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Weight Goal
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.monitor_weight, color: Colors.green),
                                const SizedBox(width: 8),
                                Text(
                                  'Weight Goal (kg)',
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _weightGoalController,
                              decoration: const InputDecoration(
                                labelText: 'Target Weight',
                                hintText: '70',
                                suffixText: 'kg',
                              ),
                              keyboardType: TextInputType.number,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Save Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isSaving ? null : _saveProfile,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).colorScheme.primary,
                          foregroundColor: Colors.white,
                        ),
                        child: _isSaving
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                widget.isFirstTime
                                    ? 'Complete Setup'
                                    : 'Save Changes',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    if (widget.isFirstTime)
                      Center(
                        child: Text(
                          '* Required fields',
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

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.primary,
          ),
    );
  }
}

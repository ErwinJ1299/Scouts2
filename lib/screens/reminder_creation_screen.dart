import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/notification_service.dart';
import '../models/reminder.dart';

class ReminderCreationScreen extends StatefulWidget {
  const ReminderCreationScreen({super.key});

  @override
  State<ReminderCreationScreen> createState() => _ReminderCreationScreenState();
}

class _ReminderCreationScreenState extends State<ReminderCreationScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;
  Reminder? _existingReminder;

  // Form fields
  final _titleController = TextEditingController();
  String _selectedType = 'medicine';
  TimeOfDay _selectedTime = TimeOfDay.now();
  final Set<int> _selectedDays = <int>{};

  // Reminder types
  final List<Map<String, dynamic>> _reminderTypes = [
    {'value': 'medicine', 'label': 'Medicine', 'icon': Icons.medication, 'emoji': '💊'},
    {'value': 'exercise', 'label': 'Exercise', 'icon': Icons.fitness_center, 'emoji': '🏃'},
    {'value': 'checkup', 'label': 'Check-up', 'icon': Icons.local_hospital, 'emoji': '🏥'},
    {'value': 'meal', 'label': 'Meal', 'icon': Icons.restaurant, 'emoji': '🍽️'},
    {'value': 'water', 'label': 'Water', 'icon': Icons.water_drop, 'emoji': '💧'},
    {'value': 'other', 'label': 'Other', 'icon': Icons.notifications, 'emoji': '📌'},
  ];

  // Days of week
  final List<Map<String, dynamic>> _weekDays = [
    {'value': 0, 'label': 'Sun'},
    {'value': 1, 'label': 'Mon'},
    {'value': 2, 'label': 'Tue'},
    {'value': 3, 'label': 'Wed'},
    {'value': 4, 'label': 'Thu'},
    {'value': 5, 'label': 'Fri'},
    {'value': 6, 'label': 'Sat'},
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    // Get reminder from route arguments if editing
    if (_existingReminder == null) {
      _existingReminder = ModalRoute.of(context)?.settings.arguments as Reminder?;
      if (_existingReminder != null) {
        _loadExistingReminder();
      } else {
        // Default: Select all days for new reminder
        _selectedDays.addAll([0, 1, 2, 3, 4, 5, 6]);
      }
    }
  }

  void _loadExistingReminder() {
    final reminder = _existingReminder!;
    _titleController.text = reminder.label;
    _selectedType = reminder.type;
    
    // Parse time
    final timeParts = reminder.time.split(':');
    _selectedTime = TimeOfDay(
      hour: int.parse(timeParts[0]),
      minute: int.parse(timeParts[1]),
    );
    
    _selectedDays.addAll(reminder.daysOfWeek);
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      helpText: 'Select Reminder Time',
    );

    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  void _toggleDay(int day) {
    setState(() {
      if (_selectedDays.contains(day)) {
        _selectedDays.remove(day);
      } else {
        _selectedDays.add(day);
      }
    });
  }

  Future<void> _saveReminder() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedDays.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one day'),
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

      // Format time as HH:mm
      final timeString = '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}';

      final reminder = Reminder(
        id: _existingReminder?.id ?? '', // Empty for new, will be generated
        patientId: userId,
        type: _selectedType,
        label: _titleController.text.trim(),
        time: timeString,
        daysOfWeek: _selectedDays.toList()..sort(),
        isActive: true,
        createdAt: _existingReminder?.createdAt ?? DateTime.now(),
      );

      // Save to Firestore and get final reminder object
      Reminder finalReminder;
      if (_existingReminder == null) {
        // New reminder - generate ID using Firestore
        final docRef = FirebaseFirestore.instance.collection('reminders').doc();
        finalReminder = reminder.copyWith(id: docRef.id);
        await firestoreService.addReminder(finalReminder);
      } else {
        // Update existing reminder
        finalReminder = reminder;
        await firestoreService.updateReminder(finalReminder);
      }

      // Schedule local notifications
      final notificationService = context.read<NotificationService>();
      await notificationService.scheduleReminder(finalReminder);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _existingReminder == null
                  ? 'Reminder created successfully! 🔔'
                  : 'Reminder updated successfully! ✅',
            ),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.of(context).pop(true); // Return true to indicate success
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving reminder: $e'),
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
    final isEditing = _existingReminder != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Reminder' : 'Create Reminder'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title Input
              Text(
                'Reminder Title',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  hintText: 'e.g., Take Metformin, Morning Walk',
                  prefixIcon: Icon(Icons.title),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Reminder Type
              Text(
                'Reminder Type',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: _reminderTypes.map((type) {
                  final isSelected = _selectedType == type['value'];
                  return FilterChip(
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          type['emoji'],
                          style: const TextStyle(fontSize: 18),
                        ),
                        const SizedBox(width: 6),
                        Text(type['label']),
                      ],
                    ),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedType = type['value'];
                      });
                    },
                    backgroundColor: Colors.grey[100],
                    selectedColor: Theme.of(context).colorScheme.primaryContainer,
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // Time Selection
              Text(
                'Time',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.access_time),
                  title: const Text('Reminder Time'),
                  subtitle: Text(
                    _selectedTime.format(context),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  trailing: const Icon(Icons.edit),
                  onTap: _selectTime,
                ),
              ),
              const SizedBox(height: 24),

              // Days of Week
              Text(
                'Repeat On',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Select the days you want to be reminded',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: _weekDays.map((day) {
                  final isSelected = _selectedDays.contains(day['value']);
                  return GestureDetector(
                    onTap: () => _toggleDay(day['value']),
                    child: CircleAvatar(
                      radius: 24,
                      backgroundColor: isSelected
                          ? Theme.of(context).colorScheme.primary
                          : Colors.grey[300],
                      child: Text(
                        day['label'],
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.black87,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // Quick Select Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        setState(() {
                          _selectedDays.clear();
                          _selectedDays.addAll([1, 2, 3, 4, 5]); // Mon-Fri
                        });
                      },
                      icon: const Icon(Icons.work_outline, size: 18),
                      label: const Text('Weekdays'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        setState(() {
                          _selectedDays.clear();
                          _selectedDays.addAll([0, 1, 2, 3, 4, 5, 6]); // All
                        });
                      },
                      icon: const Icon(Icons.calendar_month, size: 18),
                      label: const Text('Every Day'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Save Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _saveReminder,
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
                      : const Icon(Icons.check),
                  label: Text(
                    _isSaving
                        ? 'Saving...'
                        : (isEditing ? 'Update Reminder' : 'Create Reminder'),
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
                  '🔔 You\'ll receive notifications at the selected time',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

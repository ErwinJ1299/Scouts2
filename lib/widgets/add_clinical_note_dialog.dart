import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/clinical_note.dart';
import '../services/doctor_service.dart';
import '../services/auth_service.dart';

/// Dialog for adding clinical notes
class AddClinicalNoteDialog extends StatefulWidget {
  final String patientId;
  final String doctorId;

  const AddClinicalNoteDialog({
    super.key,
    required this.patientId,
    required this.doctorId,
  });

  @override
  State<AddClinicalNoteDialog> createState() => _AddClinicalNoteDialogState();
}

class _AddClinicalNoteDialogState extends State<AddClinicalNoteDialog> {
  final _formKey = GlobalKey<FormState>();
  final _noteController = TextEditingController();
  final _diagnosisController = TextEditingController();
  final _recommendationController = TextEditingController();
  final _medicationsController = TextEditingController();
  bool _isPriority = false;
  bool _isLoading = false;

  final DoctorService _doctorService = DoctorService();

  @override
  void dispose() {
    _noteController.dispose();
    _diagnosisController.dispose();
    _recommendationController.dispose();
    _medicationsController.dispose();
    super.dispose();
  }

  Future<void> _saveNote() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final currentUser = authService.currentUser;
      
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      // Get doctor name from Firestore
      final doctor = await _doctorService.getDoctor(widget.doctorId);
      final doctorName = doctor?.name ?? currentUser.email ?? 'Doctor';

      // Parse medications (comma-separated)
      final medications = _medicationsController.text
          .split(',')
          .map((m) => m.trim())
          .where((m) => m.isNotEmpty)
          .toList();

      final note = ClinicalNote(
        id: '', // Will be set by Firestore
        patientId: widget.patientId,
        doctorId: widget.doctorId,
        doctorName: doctorName,
        note: _noteController.text.trim(),
        diagnosis: _diagnosisController.text.trim().isEmpty
            ? null
            : _diagnosisController.text.trim(),
        recommendation: _recommendationController.text.trim().isEmpty
            ? null
            : _recommendationController.text.trim(),
        medications: medications.isEmpty ? null : medications,
        isPriority: _isPriority,
        createdAt: DateTime.now(),
      );

      await _doctorService.addClinicalNote(note);

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Clinical note added successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error adding note: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(28),
                  topRight: Radius.circular(28),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.note_add,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Add Clinical Note',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),

            // Form
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Diagnosis
                      TextFormField(
                        controller: _diagnosisController,
                        decoration: const InputDecoration(
                          labelText: 'Diagnosis (Optional)',
                          hintText: 'E.g., Type 2 Diabetes',
                          prefixIcon: Icon(Icons.medical_services),
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 2,
                      ),
                      const SizedBox(height: 16),

                      // Note (required)
                      TextFormField(
                        controller: _noteController,
                        decoration: const InputDecoration(
                          labelText: 'Clinical Note *',
                          hintText: 'Enter your observations and findings...',
                          prefixIcon: Icon(Icons.note),
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 4,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter a clinical note';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Recommendation
                      TextFormField(
                        controller: _recommendationController,
                        decoration: const InputDecoration(
                          labelText: 'Recommendation (Optional)',
                          hintText: 'Treatment plan, lifestyle changes, etc.',
                          prefixIcon: Icon(Icons.recommend),
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 3,
                      ),
                      const SizedBox(height: 16),

                      // Medications
                      TextFormField(
                        controller: _medicationsController,
                        decoration: const InputDecoration(
                          labelText: 'Medications (Optional)',
                          hintText: 'Comma-separated: Metformin, Aspirin',
                          prefixIcon: Icon(Icons.medication),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Priority toggle
                      SwitchListTile(
                        title: const Text('Mark as Priority'),
                        subtitle: const Text(
                          'Important notes requiring immediate attention',
                        ),
                        value: _isPriority,
                        onChanged: (value) {
                          setState(() {
                            _isPriority = value;
                          });
                        },
                        activeColor: Colors.red,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Actions
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(28),
                  bottomRight: Radius.circular(28),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _isLoading
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _saveNote,
                    icon: _isLoading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.save),
                    label: Text(_isLoading ? 'Saving...' : 'Save Note'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

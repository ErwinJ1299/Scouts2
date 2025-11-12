import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/patient.dart';
import '../models/clinical_note.dart';
import '../models/reading.dart';
import '../services/doctor_service.dart';
import '../services/health_insights_service.dart';
import '../widgets/health_trend_chart.dart';
import '../widgets/steps_bar_chart.dart';
import '../widgets/add_clinical_note_dialog.dart';
import '../widgets/health_insights_card.dart';
import '../utils/responsive.dart';

/// Detailed view of patient for doctor
class DoctorPatientDetailScreen extends StatefulWidget {
  final String patientId;
  final String doctorId;

  const DoctorPatientDetailScreen({
    super.key,
    required this.patientId,
    required this.doctorId,
  });

  @override
  State<DoctorPatientDetailScreen> createState() =>
      _DoctorPatientDetailScreenState();
}

class _DoctorPatientDetailScreenState extends State<DoctorPatientDetailScreen>
    with SingleTickerProviderStateMixin {
  final DoctorService _doctorService = DoctorService();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Patient Details'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Overview', icon: Icon(Icons.dashboard, size: 20)),
            Tab(text: 'AI Insights', icon: Icon(Icons.psychology, size: 20)),
            Tab(text: 'Charts', icon: Icon(Icons.show_chart, size: 20)),
            Tab(text: 'Notes', icon: Icon(Icons.note_alt, size: 20)),
          ],
        ),
      ),
      body: FutureBuilder<Patient?>(
        future: _doctorService.getPatient(widget.patientId),
        builder: (context, patientSnapshot) {
          if (patientSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (patientSnapshot.hasError || patientSnapshot.data == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error loading patient: ${patientSnapshot.error}'),
                ],
              ),
            );
          }

          final patient = patientSnapshot.data!;

          return TabBarView(
            controller: _tabController,
            children: [
              _buildOverviewTab(patient),
              _buildAIInsightsTab(patient),
              _buildChartsTab(patient),
              _buildNotesTab(patient),
            ],
          );
        },
      ),
    );
  }

  Widget _buildOverviewTab(Patient patient) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(Responsive.getValue(
        context,
        mobile: 16.0,
        tablet: 24.0,
        desktop: 32.0,
      )),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: Responsive.getMaxContentWidth(context),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPatientInfoCard(patient),
              const SizedBox(height: 16),
              _buildRecentReadingsSection(patient),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPatientInfoCard(Patient patient) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: Text(
                patient.name.isNotEmpty ? patient.name[0].toUpperCase() : 'P',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              patient.name,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              patient.email,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildInfoChip(
                  icon: Icons.cake,
                  label: '${patient.age ?? "N/A"} years',
                ),
                _buildInfoChip(
                  icon: Icons.person,
                  label: patient.gender ?? 'N/A',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentReadingsSection(Patient patient) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Health conditions
        if (patient.conditions.isNotEmpty) ...[
          const Text(
            'Health Conditions',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: patient.conditions.map((condition) {
                  return Chip(
                    label: Text(condition),
                    avatar: const Icon(Icons.medical_services, size: 18),
                    backgroundColor: Colors.red[50],
                    labelStyle: TextStyle(
                      color: Colors.red[700],
                      fontWeight: FontWeight.w500,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Target goals
          const Text(
            'Health Goals',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  if (patient.targetGlucoseMin != null &&
                      patient.targetGlucoseMax != null)
                    _buildGoalRow(
                      icon: Icons.bloodtype,
                      label: 'Glucose Target',
                      value:
                          '${patient.targetGlucoseMin}-${patient.targetGlucoseMax} mg/dL',
                      color: Colors.red,
                    ),
                  if (patient.targetBpSystolic != null &&
                      patient.targetBpDiastolic != null) ...[
                    const Divider(height: 24),
                    _buildGoalRow(
                      icon: Icons.favorite,
                      label: 'BP Target',
                      value: (patient.targetBpSystolicMin != null &&
                              patient.targetBpSystolicMax != null &&
                              patient.targetBpDiastolicMin != null &&
                              patient.targetBpDiastolicMax != null)
                          ? '${patient.targetBpSystolicMin}-${patient.targetBpSystolicMax} / ${patient.targetBpDiastolicMin}-${patient.targetBpDiastolicMax} mmHg'
                          : '${patient.targetBpSystolic}/${patient.targetBpDiastolic} mmHg',
                      color: Colors.blue,
                    ),
                  ],
                  if (patient.targetWeight != null) ...[
                    const Divider(height: 24),
                    _buildGoalRow(
                      icon: Icons.monitor_weight,
                      label: 'Weight Target',
                      value: '${patient.targetWeight} kg',
                      color: Colors.orange,
                    ),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Recent readings
          const Text(
            'Recent Readings',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          FutureBuilder<List<Reading>>(
            future: _doctorService.getPatientReadings(widget.patientId, limit: 5),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final readings = snapshot.data ?? [];
              if (readings.isEmpty) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(40),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.analytics_outlined,
                              size: 48, color: Colors.grey[400]),
                          const SizedBox(height: 12),
                          Text(
                            'No readings yet',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }

              return Column(
                children: readings.map((reading) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.blue[100],
                        child: const Icon(Icons.health_and_safety, size: 20),
                      ),
                      title: Text(
                        DateFormat('MMM dd, yyyy').format(reading.createdAt),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        _formatReadingDetails(reading),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Icon(Icons.arrow_forward_ios,
                          size: 14, color: Colors.grey[400]),
                    ),
                  );
                }).toList(),
              );
            },
          ),
      ],
    );
  }

  Widget _buildAIInsightsTab(Patient patient) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(Responsive.getValue(
        context,
        mobile: 16.0,
        tablet: 24.0,
        desktop: 32.0,
      )),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: Responsive.getMaxContentWidth(context),
          ),
          child: FutureBuilder<List<Reading>>(
            future: _doctorService.getPatientReadings(widget.patientId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final readings = snapshot.data ?? [];
              
              return FutureBuilder<HealthInsights>(
                future: HealthInsightsService().generateInsights(
                  readings: readings,
                  targetGlucoseMin: patient.targetGlucoseMin,
                  targetGlucoseMax: patient.targetGlucoseMax,
                  targetBpSystolic: patient.targetBpSystolic,
                  targetBpDiastolic: patient.targetBpDiastolic,
                ),
                builder: (context, insightsSnapshot) {
                  if (insightsSnapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final insights = insightsSnapshot.data;
                  if (insights == null) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.psychology_outlined, 
                              size: 80, color: Colors.grey[400]),
                          const SizedBox(height: 16),
                          Text(
                            'Unable to generate insights',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey[700],
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Doctor instructions
                      Card(
                        color: Colors.blue.shade50,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Icon(Icons.info_outline, color: Colors.blue.shade700),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'AI-generated insights based on last ${readings.length} readings. Use this to quickly identify patterns and risks.',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.blue.shade900,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // AI Insights Card
                      HealthInsightsCard(insights: insights),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildChartsTab(Patient patient) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(Responsive.getValue(
        context,
        mobile: 16.0,
        tablet: 24.0,
        desktop: 32.0,
      )),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: Responsive.getMaxContentWidth(context),
          ),
          child: FutureBuilder<List<Reading>>(
            future: _doctorService.getPatientReadings(widget.patientId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final readings = snapshot.data ?? [];
              if (readings.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.show_chart, size: 80, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        'No data to visualize',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                );
              }

              final glucoseReadings =
                  readings.where((r) => r.glucose != null).toList();
              final bpReadings = readings
                  .where((r) => r.bpSystolic != null && r.bpDiastolic != null)
                  .toList();
              final stepsReadings = readings.where((r) => r.steps != null).toList();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (glucoseReadings.isNotEmpty) ...[
                    const Text(
                      'Glucose Trends',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                HealthTrendChart(
                  readings: glucoseReadings,
                  dataType: 'glucose',
                  title: 'Blood Glucose',
                  color: Colors.red,
                  unit: 'mg/dL',
                ),
                const SizedBox(height: 24),
              ],
              if (bpReadings.isNotEmpty) ...[
                const Text(
                  'Blood Pressure Trends',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                HealthTrendChart(
                  readings: bpReadings,
                  dataType: 'systolic',
                  title: 'Systolic BP',
                  color: Colors.blue,
                  unit: 'mmHg',
                ),
                const SizedBox(height: 16),
                HealthTrendChart(
                  readings: bpReadings,
                  dataType: 'diastolic',
                  title: 'Diastolic BP',
                  color: Colors.purple,
                  unit: 'mmHg',
                ),
                const SizedBox(height: 24),
              ],
              if (stepsReadings.isNotEmpty) ...[
                const Text(
                  'Activity Trends',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                StepsBarChart(readings: stepsReadings),
              ],
            ],
          );
        },
      ),
        ),
      ),
    );
  }

  Widget _buildNotesTab(Patient patient) {
    return Column(
      children: [
        Expanded(
          child: StreamBuilder<List<ClinicalNote>>(
            stream: _doctorService.streamPatientNotes(widget.patientId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final notes = snapshot.data ?? [];
              if (notes.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.note_add, size: 80, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        'No clinical notes yet',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[700],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Add your first note below',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                );
              }

              return Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: Responsive.getMaxContentWidth(context),
                  ),
                  child: ListView.builder(
                    padding: EdgeInsets.all(Responsive.getValue(
                      context,
                      mobile: 16.0,
                      tablet: 24.0,
                      desktop: 32.0,
                    )),
                    itemCount: notes.length,
                    itemBuilder: (context, index) {
                      final note = notes[index];
                      return _buildNoteCard(note);
                    },
                  ),
                ),
              );
            },
          ),
        ),

        // Add note button (fixed at bottom)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: Responsive.getMaxContentWidth(context),
              ),
              child: SafeArea(
                child: ElevatedButton.icon(
                  onPressed: () => _showAddNoteDialog(context, patient),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Clinical Note'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoChip({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.grey[700]),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalRow({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 24, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNoteCard(ClinicalNote note) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: Colors.blue[100],
                  child: const Icon(Icons.person, size: 18),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        note.doctorName,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        note.formattedDate,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                if (note.isPriority)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'PRIORITY',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.red[700],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (note.diagnosis != null) ...[
              Text(
                'Diagnosis',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                note.diagnosis!,
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 8),
            ],
            Text(
              'Note',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              note.note,
              style: const TextStyle(fontSize: 14),
            ),
            if (note.recommendation != null) ...[
              const SizedBox(height: 8),
              Text(
                'Recommendation',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                note.recommendation!,
                style: const TextStyle(fontSize: 14),
              ),
            ],
            if (note.medications != null && note.medications!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Medications',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: note.medications!.map((med) {
                  return Chip(
                    label: Text(med),
                    backgroundColor: Colors.green[50],
                    labelStyle: TextStyle(
                      fontSize: 12,
                      color: Colors.green[700],
                    ),
                    visualDensity: VisualDensity.compact,
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatReadingDetails(Reading reading) {
    final details = <String>[];
    if (reading.glucose != null) {
      details.add('Glucose: ${reading.glucose} mg/dL');
    }
    if (reading.bpSystolic != null) {
      details.add('Systolic: ${reading.bpSystolic} mmHg');
    }
    if (reading.bpDiastolic != null) {
      details.add('Diastolic: ${reading.bpDiastolic} mmHg');
    }
    if (reading.steps != null) {
      details.add('Steps: ${reading.steps}');
    }
    return details.join(' • ');
  }

  void _showAddNoteDialog(BuildContext context, Patient patient) {
    showDialog(
      context: context,
      builder: (context) => AddClinicalNoteDialog(
        patientId: widget.patientId,
        doctorId: widget.doctorId,
      ),
    );
  }
}

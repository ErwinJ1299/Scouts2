import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/firestore_service.dart';
import '../models/reading.dart';
import '../widgets/health_trend_chart.dart';
import '../widgets/steps_bar_chart.dart';

/// Comprehensive health data visualization dashboard
class HealthVisualizationTab extends StatefulWidget {
  final String userId;

  const HealthVisualizationTab({
    super.key,
    required this.userId,
  });

  @override
  State<HealthVisualizationTab> createState() => _HealthVisualizationTabState();
}

class _HealthVisualizationTabState extends State<HealthVisualizationTab> {
  String _selectedPeriod = '7days'; // 7days, 30days, 90days, all

  @override
  Widget build(BuildContext context) {
    final firestoreService = Provider.of<FirestoreService>(context, listen: false);

    return FutureBuilder<List<Reading>>(
      future: _fetchReadings(firestoreService),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final readings = snapshot.data ?? [];

        if (readings.isEmpty) {
          return _buildEmptyState(context);
        }

        // Filter readings based on selected period
        final filteredReadings = _filterReadingsByPeriod(readings);

        return RefreshIndicator(
          onRefresh: () async {
            setState(() {}); // Triggers rebuild and refetch
          },
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Period Selector
              _buildPeriodSelector(),
              const SizedBox(height: 16),

              // Summary Stats Cards
              _buildSummaryStats(filteredReadings),
              const SizedBox(height: 24),

              // Glucose Trend Chart
              HealthTrendChart(
                readings: filteredReadings,
                dataType: 'glucose',
                color: Colors.red,
                title: 'Blood Glucose',
                unit: 'mg/dL',
              ),
              const SizedBox(height: 16),

              // Blood Pressure Charts
              HealthTrendChart(
                readings: filteredReadings,
                dataType: 'systolic',
                color: Colors.blue,
                title: 'Systolic BP',
                unit: 'mmHg',
              ),
              const SizedBox(height: 16),

              HealthTrendChart(
                readings: filteredReadings,
                dataType: 'diastolic',
                color: Colors.purple,
                title: 'Diastolic BP',
                unit: 'mmHg',
              ),
              const SizedBox(height: 16),

              // Steps Bar Chart
              StepsBarChart(
                readings: filteredReadings,
              ),
              const SizedBox(height: 24),

              // Detailed Stats Table
              _buildDetailedStatsTable(filteredReadings),
              const SizedBox(height: 16),

              // Health Insights
              _buildHealthInsights(filteredReadings),
            ],
          ),
        );
      },
    );
  }

  Future<List<Reading>> _fetchReadings(FirestoreService firestoreService) async {
    // Fetch all readings and sort by date (newest first)
    final readings = await firestoreService.streamReadings(widget.userId).first;
    readings.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return readings;
  }

  List<Reading> _filterReadingsByPeriod(List<Reading> readings) {
    final now = DateTime.now();
    switch (_selectedPeriod) {
      case '7days':
        final cutoff = now.subtract(const Duration(days: 7));
        return readings.where((r) => r.createdAt.isAfter(cutoff)).toList();
      case '30days':
        final cutoff = now.subtract(const Duration(days: 30));
        return readings.where((r) => r.createdAt.isAfter(cutoff)).toList();
      case '90days':
        final cutoff = now.subtract(const Duration(days: 90));
        return readings.where((r) => r.createdAt.isAfter(cutoff)).toList();
      case 'all':
      default:
        return readings;
    }
  }

  Widget _buildPeriodSelector() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            const Icon(Icons.date_range, size: 20),
            const SizedBox(width: 8),
            const Text(
              'Period:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                      value: '7days',
                      label: Text('7 Days'),
                    ),
                    ButtonSegment(
                      value: '30days',
                      label: Text('30 Days'),
                    ),
                    ButtonSegment(
                      value: '90days',
                      label: Text('90 Days'),
                    ),
                    ButtonSegment(
                      value: 'all',
                      label: Text('All Time'),
                    ),
                  ],
                  selected: {_selectedPeriod},
                  onSelectionChanged: (Set<String> newSelection) {
                    setState(() {
                      _selectedPeriod = newSelection.first;
                    });
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryStats(List<Reading> readings) {
    final glucoseReadings = readings.where((r) => r.glucose != null).toList();
    final bpReadings = readings.where((r) => r.bpSystolic != null && r.bpDiastolic != null).toList();
    final stepsReadings = readings.where((r) => r.steps != null).toList();

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            context,
            icon: Icons.bloodtype,
            title: 'Glucose',
            value: glucoseReadings.isNotEmpty
                ? '${_calculateAverage(glucoseReadings.map((r) => r.glucose!).toList()).toInt()}'
                : 'N/A',
            subtitle: 'Avg mg/dL',
            color: Colors.red,
            count: glucoseReadings.length,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            context,
            icon: Icons.favorite,
            title: 'Blood Pressure',
            value: bpReadings.isNotEmpty
                ? '${_calculateAverage(bpReadings.map((r) => r.bpSystolic!.toDouble()).toList()).toInt()}/${_calculateAverage(bpReadings.map((r) => r.bpDiastolic!.toDouble()).toList()).toInt()}'
                : 'N/A',
            subtitle: 'Avg mmHg',
            color: Colors.blue,
            count: bpReadings.length,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            context,
            icon: Icons.directions_walk,
            title: 'Steps',
            value: stepsReadings.isNotEmpty
                ? '${_calculateAverage(stepsReadings.map((r) => r.steps!.toDouble()).toList()).toInt()}'
                : 'N/A',
            subtitle: 'Avg/day',
            color: Colors.green,
            count: stepsReadings.length,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
    required String subtitle,
    required Color color,
    required int count,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              '$count readings',
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailedStatsTable(List<Reading> readings) {
    final glucoseReadings = readings.where((r) => r.glucose != null).map((r) => r.glucose!).toList();
    final systolicReadings = readings.where((r) => r.bpSystolic != null).map((r) => r.bpSystolic!.toDouble()).toList();
    final diastolicReadings = readings.where((r) => r.bpDiastolic != null).map((r) => r.bpDiastolic!.toDouble()).toList();
    final stepsReadings = readings.where((r) => r.steps != null).map((r) => r.steps!.toDouble()).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.analytics, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Detailed Statistics',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Table(
              border: TableBorder.all(color: Colors.grey[300]!),
              columnWidths: const {
                0: FlexColumnWidth(2),
                1: FlexColumnWidth(1),
                2: FlexColumnWidth(1),
                3: FlexColumnWidth(1),
              },
              children: [
                TableRow(
                  decoration: BoxDecoration(color: Colors.grey[100]),
                  children: [
                    _buildTableHeader('Metric'),
                    _buildTableHeader('Avg'),
                    _buildTableHeader('Min'),
                    _buildTableHeader('Max'),
                  ],
                ),
                if (glucoseReadings.isNotEmpty)
                  _buildTableRow(
                    'Glucose (mg/dL)',
                    glucoseReadings,
                    Colors.red,
                  ),
                if (systolicReadings.isNotEmpty)
                  _buildTableRow(
                    'Systolic BP (mmHg)',
                    systolicReadings,
                    Colors.blue,
                  ),
                if (diastolicReadings.isNotEmpty)
                  _buildTableRow(
                    'Diastolic BP (mmHg)',
                    diastolicReadings,
                    Colors.purple,
                  ),
                if (stepsReadings.isNotEmpty)
                  _buildTableRow(
                    'Steps',
                    stepsReadings,
                    Colors.green,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTableHeader(String text) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  TableRow _buildTableRow(String label, List<double> values, Color color) {
    final avg = _calculateAverage(values);
    final min = values.reduce((a, b) => a < b ? a : b);
    final max = values.reduce((a, b) => a > b ? a : b);

    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(
            label,
            style: TextStyle(fontSize: 11, color: color),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(
            avg.toInt().toString(),
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(
            min.toInt().toString(),
            style: const TextStyle(fontSize: 11),
            textAlign: TextAlign.center,
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(
            max.toInt().toString(),
            style: const TextStyle(fontSize: 11),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  Widget _buildHealthInsights(List<Reading> readings) {
    final insights = _generateInsights(readings);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.lightbulb, size: 20, color: Colors.amber),
                const SizedBox(width: 8),
                Text(
                  'Health Insights',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...insights.map((insight) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    insight['icon'] as String,
                    style: const TextStyle(fontSize: 20),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      insight['text'] as String,
                      style: TextStyle(
                        color: insight['color'] as Color,
                      ),
                    ),
                  ),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _generateInsights(List<Reading> readings) {
    final insights = <Map<String, dynamic>>[];

    // Glucose insights
    final glucoseReadings = readings.where((r) => r.glucose != null).map((r) => r.glucose!).toList();
    if (glucoseReadings.isNotEmpty) {
      final avgGlucose = _calculateAverage(glucoseReadings);
      if (avgGlucose < 70) {
        insights.add({
          'icon': '⚠️',
          'text': 'Your average glucose is low (${avgGlucose.toInt()} mg/dL). Consider consulting your doctor.',
          'color': Colors.red,
        });
      } else if (avgGlucose > 140) {
        insights.add({
          'icon': '⚠️',
          'text': 'Your average glucose is high (${avgGlucose.toInt()} mg/dL). Monitor closely and consult your doctor.',
          'color': Colors.orange,
        });
      } else {
        insights.add({
          'icon': '✅',
          'text': 'Your glucose levels are in a healthy range (${avgGlucose.toInt()} mg/dL).',
          'color': Colors.green,
        });
      }
    }

    // Blood pressure insights
    final systolicReadings = readings.where((r) => r.bpSystolic != null).map((r) => r.bpSystolic!.toDouble()).toList();
    if (systolicReadings.isNotEmpty) {
      final avgSystolic = _calculateAverage(systolicReadings);
      if (avgSystolic > 140) {
        insights.add({
          'icon': '❤️',
          'text': 'Your systolic BP is elevated (${avgSystolic.toInt()} mmHg). Consider lifestyle changes and consult your doctor.',
          'color': Colors.red,
        });
      } else if (avgSystolic < 90) {
        insights.add({
          'icon': '❤️',
          'text': 'Your systolic BP is low (${avgSystolic.toInt()} mmHg). Stay hydrated and monitor regularly.',
          'color': Colors.orange,
        });
      } else {
        insights.add({
          'icon': '✅',
          'text': 'Your blood pressure is in a healthy range.',
          'color': Colors.green,
        });
      }
    }

    // Steps insights
    final stepsReadings = readings.where((r) => r.steps != null).map((r) => r.steps!.toDouble()).toList();
    if (stepsReadings.isNotEmpty) {
      final avgSteps = _calculateAverage(stepsReadings);
      if (avgSteps >= 10000) {
        insights.add({
          'icon': '🎉',
          'text': 'Great job! You\'re averaging ${avgSteps.toInt()} steps per day. Keep it up!',
          'color': Colors.green,
        });
      } else if (avgSteps >= 5000) {
        insights.add({
          'icon': '👟',
          'text': 'Good progress! Try to increase your daily steps to 10,000.',
          'color': Colors.blue,
        });
      } else {
        insights.add({
          'icon': '💪',
          'text': 'Try to increase your daily activity. Aim for at least 5,000 steps per day.',
          'color': Colors.orange,
        });
      }
    }

    // Consistency insight
    if (readings.length >= 7) {
      insights.add({
        'icon': '📊',
        'text': 'Great consistency! You\'ve logged ${readings.length} readings. Keep tracking your health!',
        'color': Colors.blue,
      });
    }

    return insights;
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.show_chart,
              size: 100,
              color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
            ),
            const SizedBox(height: 24),
            Text(
              'No Health Data Yet',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Start logging your health data to see beautiful charts and insights here!',
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                // Navigate to health data entry
                DefaultTabController.of(context).animateTo(1); // Health tab
              },
              icon: const Icon(Icons.add),
              label: const Text('Log Health Data'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _calculateAverage(List<double> values) {
    if (values.isEmpty) return 0;
    return values.reduce((a, b) => a + b) / values.length;
  }
}

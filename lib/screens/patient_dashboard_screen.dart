import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/notification_service.dart';
import '../services/health_insights_service.dart';
import '../models/patient.dart';
import '../models/reminder.dart';
import '../models/reading.dart';
import '../models/gamification_progress.dart';
import '../widgets/gamification_stats_card.dart';
import '../widgets/health_visualization_tab.dart';
import '../widgets/health_insights_card.dart';
import 'wearable_sync_screen.dart';
import 'patient_profile_screen.dart';

class PatientDashboardScreen extends StatefulWidget {
  const PatientDashboardScreen({super.key});

  @override
  State<PatientDashboardScreen> createState() => _PatientDashboardScreenState();
}

class _PatientDashboardScreenState extends State<PatientDashboardScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);
    final userId = authService.currentUser?.uid ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Health Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.watch),
            tooltip: 'Sync Wearable',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const WearableSyncScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authService.signOut();
            },
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          DashboardTab(userId: userId),
          RemindersTab(userId: userId),
          HealthVisualizationTab(userId: userId),
          ProgressTab(userId: userId),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pushNamed(context, '/health-data-entry');
        },
        icon: const Icon(Icons.add),
        label: const Text('Log Health Data'),
        tooltip: 'Add new health reading',
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications),
            label: 'Reminders',
          ),
          NavigationDestination(
            icon: Icon(Icons.show_chart),
            label: 'Charts',
          ),
          NavigationDestination(
            icon: Icon(Icons.star),
            label: 'Progress',
          ),
        ],
      ),
    );
  }
}

// ==================== DASHBOARD TAB ====================
class DashboardTab extends StatelessWidget {
  final String userId;

  const DashboardTab({super.key, required this.userId});

  int _getPoints(String taskType) {
    switch (taskType.toLowerCase()) {
      case 'medicine':
        return 10;
      case 'exercise':
        return 15;
      case 'checkup':
        return 20;
      case 'meal':
        return 5;
      case 'water':
        return 5;
      default:
        return 10;
    }
  }

  Widget _buildMotivationalBanner(BuildContext context, Patient patient) {
    final points = patient.points;
    final streak = patient.streak;
    
    String message = "Every step counts! You've got this! 🌟";
    String icon = "🌟";
    
    // Streak-based messages
    if (streak >= 30) {
      message = "Incredible! 30-day streak! You're unstoppable!";
      icon = "👑";
    } else if (streak >= 14) {
      message = "Amazing! 2 weeks strong! Keep it up!";
      icon = "🔥";
    } else if (streak >= 7) {
      message = "Great job keeping your streak alive!";
      icon = "💪";
    } else if (streak >= 3) {
      message = "Nice! You're building consistency!";
      icon = "👏";
    } else if (points >= 500) {
      message = "You're a health superstar! 500+ points!";
      icon = "🏆";
    } else if (points >= 200) {
      message = "Fantastic progress! Keep going strong!";
      icon = "🚀";
    } else if (points >= 100) {
      message = "You've earned 100 points! Amazing work!";
      icon = "✨";
    } else if (points >= 50) {
      message = "You're growing! Halfway to 100 points!";
      icon = "🌱";
    }
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.teal.shade100,
            Colors.blue.shade100,
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.teal.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 32)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final firestoreService = Provider.of<FirestoreService>(context, listen: false);

    // Combine both streams to avoid double rebuilds
    return StreamBuilder<Patient?>(
      stream: firestoreService.streamPatient(userId).distinct(),
      builder: (context, patientSnapshot) {
        if (patientSnapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final patient = patientSnapshot.data;
        if (patient == null) {
          // Show welcome screen with button to create profile
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.person_add,
                    size: 100,
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Welcome!',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Let\'s create your health profile to get started',
                    style: Theme.of(context).textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PatientProfileScreen(
                            isFirstTime: true,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Create Profile'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            // Force refresh by returning Future
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome Card with Profile Info
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 30,
                              child: Text(
                                patient.name.isNotEmpty
                                    ? patient.name[0].toUpperCase()
                                    : 'P',
                                style: const TextStyle(fontSize: 24),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Welcome, ${patient.name}!',
                                    style: Theme.of(context).textTheme.titleLarge,
                                  ),
                                  const SizedBox(height: 4),
                                  if (patient.age != null || patient.gender != null)
                                    Text(
                                      '${patient.age ?? 'N/A'} years old${patient.gender != null ? " • ${patient.gender}" : ""}',
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${patient.points} points • ${patient.streak} day streak 🔥',
                                    style: Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit),
                              tooltip: 'Edit Profile',
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const PatientProfileScreen(
                                      isFirstTime: false,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                        // Show health conditions if available
                        if (patient.conditions.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          const Divider(),
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Health Conditions:',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: patient.conditions.map((condition) {
                              return Chip(
                                label: Text(
                                  condition,
                                  style: const TextStyle(fontSize: 12),
                                ),
                                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              );
                            }).toList(),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Motivational Message Banner (using patient data to avoid double rebuild)
                _buildMotivationalBanner(context, patient),
                const SizedBox(height: 16),

                // Today's Reminders
                Text(
                  'Today\'s Tasks',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                StreamBuilder<List<Reminder>>(
                  stream: firestoreService.streamReminders(userId).distinct(),
                  builder: (context, reminderSnapshot) {
                    if (reminderSnapshot.connectionState == ConnectionState.waiting) {
                      return const Card(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      );
                    }

                    final reminders = reminderSnapshot.data ?? [];
                    final today = DateTime.now().weekday % 7; // Convert to 0=Sunday
                    final todayReminders =
                        reminders.where((r) => r.daysOfWeek.contains(today)).toList();

                    if (todayReminders.isEmpty) {
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            'No tasks scheduled for today',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ),
                      );
                    }

                    // Stream completed task IDs to filter out completed tasks
                    return StreamBuilder<List<String>>(
                      stream: firestoreService.streamTodayCompletedTaskIds(userId).distinct(),
                      builder: (context, completedSnapshot) {
                        final completedIds = completedSnapshot.data ?? [];
                        
                        // Filter out completed tasks
                        final pendingTasks = todayReminders
                            .where((r) => !completedIds.contains(r.id))
                            .toList();

                        if (pendingTasks.isEmpty) {
                          return Card(
                            color: Colors.green.shade50,
                            child: const Padding(
                              padding: EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Icon(Icons.check_circle, color: Colors.green, size: 32),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      'All tasks completed for today! 🎉',
                                      style: TextStyle(
                                        color: Colors.green,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }

                        return Column(
                          children: pendingTasks.map((reminder) {
                            return Card(
                              child: ListTile(
                                leading: Text(
                                  reminder.getIconEmoji(),
                                  style: const TextStyle(fontSize: 32),
                                ),
                                title: Text(reminder.label),
                                subtitle: Text('${reminder.time} • ${reminder.type}'),
                                trailing: ElevatedButton(
                                  onPressed: () async {
                                    final success = await firestoreService.markTaskCompleted(
                                      userId,
                                      reminder.id,
                                      reminder.type,
                                    );
                                    if (context.mounted) {
                                      if (success) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text('Task completed! +${_getPoints(reminder.type)} points 🎉'),
                                            backgroundColor: Colors.green,
                                          ),
                                        );
                                      } else {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('Already completed today!'),
                                            backgroundColor: Colors.orange,
                                          ),
                                        );
                                      }
                                    }
                                  },
                                  child: const Text('Done'),
                                ),
                              ),
                            );
                          }).toList(),
                        );
                      },
                    );
                  },
                ),
                const SizedBox(height: 16),

                // Latest Health Readings
                Text(
                  'Latest Health Readings',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                FutureBuilder<Reading?>(
                  future: firestoreService.getLatestReading(userId),
                  builder: (context, readingSnapshot) {
                    if (readingSnapshot.connectionState == ConnectionState.waiting) {
                      return const Card(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      );
                    }

                    final reading = readingSnapshot.data;
                    if (reading == null) {
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            'No readings available',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ),
                      );
                    }

                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                if (reading.glucose != null)
                                  _buildReadingItem(
                                    context,
                                    '🩸',
                                    'Glucose',
                                    '${reading.glucose!.toInt()} mg/dL',
                                  ),
                                if (reading.bpSystolic != null)
                                  _buildReadingItem(
                                    context,
                                    '❤️',
                                    'Systolic',
                                    '${reading.bpSystolic} mmHg',
                                  ),
                                if (reading.bpDiastolic != null)
                                  _buildReadingItem(
                                    context,
                                    '💙',
                                    'Diastolic',
                                    '${reading.bpDiastolic} mmHg',
                                  ),
                                if (reading.steps != null)
                                  _buildReadingItem(
                                    context,
                                    '👟',
                                    'Steps',
                                    '${reading.steps}',
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Last updated: ${DateFormat('MMM dd, HH:mm').format(reading.createdAt)}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),

                // AI Health Insights
                Text(
                  '🤖 AI Health Insights',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                FutureBuilder<List<Reading>>(
                  future: firestoreService.getReadings(userId, limit: 30), // Last 30 days
                  builder: (context, readingsSnapshot) {
                    if (readingsSnapshot.connectionState == ConnectionState.waiting) {
                      return const Card(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      );
                    }

                    final readings = readingsSnapshot.data ?? [];
                    
                    return FutureBuilder<HealthInsights>(
                      future: HealthInsightsService().generateInsights(
                        readings: readings,
                        targetGlucoseMin: 80,
                        targetGlucoseMax: 120,
                        targetBpSystolic: 120,
                        targetBpDiastolic: 80,
                      ),
                      builder: (context, insightsSnapshot) {
                        if (insightsSnapshot.connectionState == ConnectionState.waiting) {
                          return const Card(
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: Center(child: CircularProgressIndicator()),
                            ),
                          );
                        }

                        final insights = insightsSnapshot.data;
                        if (insights == null) {
                          return Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Text(
                                'Unable to generate insights',
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                            ),
                          );
                        }

                        return HealthInsightsCard(insights: insights);
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildReadingItem(
    BuildContext context,
    String emoji,
    String label,
    String value,
  ) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 32)),
        const SizedBox(height: 4),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 2),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ],
    );
  }
}

// ==================== REMINDERS TAB ====================
class RemindersTab extends StatelessWidget {
  final String userId;

  const RemindersTab({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    final firestoreService = Provider.of<FirestoreService>(context, listen: false);

    return StreamBuilder<List<Reminder>>(
      stream: firestoreService.streamReminders(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final reminders = snapshot.data ?? [];

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'All Reminders',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            if (reminders.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(
                    child: Text('No reminders yet'),
                  ),
                ),
              )
            else
              ...reminders.map((reminder) {
                return Card(
                  child: ListTile(
                    leading: Text(
                      reminder.getIconEmoji(),
                      style: const TextStyle(fontSize: 32),
                    ),
                    title: Text(reminder.label),
                    subtitle: Text(
                      '${reminder.time} • ${_getDaysText(reminder.daysOfWeek)}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Switch(
                          value: reminder.isActive,
                          onChanged: (value) async {
                            final notificationService = context.read<NotificationService>();
                            final updatedReminder = reminder.copyWith(isActive: value);
                            
                            // Update in Firestore
                            await firestoreService.updateReminder(updatedReminder);
                            
                            // Schedule or cancel notification
                            if (value) {
                              await notificationService.scheduleReminder(updatedReminder);
                            } else {
                              await notificationService.cancelReminder(reminder.id);
                            }
                          },
                        ),
                        PopupMenuButton<String>(
                          onSelected: (value) async {
                            if (value == 'edit') {
                              await Navigator.pushNamed(
                                context,
                                '/reminder-creation',
                                arguments: reminder,
                              );
                            } else if (value == 'delete') {
                              final confirmed = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Delete Reminder'),
                                  content: Text(
                                    'Are you sure you want to delete "${reminder.label}"?',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.of(context).pop(false),
                                      child: const Text('Cancel'),
                                    ),
                                    TextButton(
                                      onPressed: () => Navigator.of(context).pop(true),
                                      child: const Text(
                                        'Delete',
                                        style: TextStyle(color: Colors.red),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                              
                              if (confirmed == true) {
                                // Cancel notifications before deleting
                                final notificationService = context.read<NotificationService>();
                                await notificationService.cancelReminder(reminder.id);
                                
                                // Delete from Firestore
                                await firestoreService.deleteReminder(reminder.id);
                                
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Reminder deleted'),
                                    ),
                                  );
                                }
                              }
                            }
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: 'edit',
                              child: Row(
                                children: [
                                  Icon(Icons.edit, size: 20),
                                  SizedBox(width: 8),
                                  Text('Edit'),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(Icons.delete, size: 20, color: Colors.red),
                                  SizedBox(width: 8),
                                  Text('Delete', style: TextStyle(color: Colors.red)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }),
            const SizedBox(height: 16),
            
            // Debug buttons - 3 buttons in a row
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final notificationService = context.read<NotificationService>();
                      await notificationService.showTestNotification();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('🔔 Instant test sent!'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.notifications_active, size: 18),
                    label: const Text('Instant', style: TextStyle(fontSize: 12)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.secondary,
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      if (reminders.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Create a reminder first!'),
                            backgroundColor: Colors.orange,
                          ),
                        );
                        return;
                      }
                      final notificationService = context.read<NotificationService>();
                      await notificationService.scheduleTestReminder(reminders.first);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('🧪 Will ring in 10 seconds!'),
                            backgroundColor: Colors.blue,
                            duration: Duration(seconds: 10),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.timer, size: 18),
                    label: const Text('10sec', style: TextStyle(fontSize: 12)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.blue,
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 8),
            
            ElevatedButton.icon(
              onPressed: () async {
                final result = await Navigator.pushNamed(context, '/reminder-creation');
                if (result == true) {
                  // Reminder was created/updated successfully
                  // Stream will automatically update the UI
                }
              },
              icon: const Icon(Icons.add),
              label: const Text('Add Reminder'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        );
      },
    );
  }

  String _getDaysText(List<int> days) {
    if (days.length == 7) return 'Every day';
    if (days.isEmpty) return 'No days';
    const dayNames = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    return days.map((d) => dayNames[d]).join(', ');
  }
}

// ==================== PROGRESS TAB ====================
class ProgressTab extends StatelessWidget {
  final String userId;

  const ProgressTab({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    final firestoreService = Provider.of<FirestoreService>(context, listen: false);

    return StreamBuilder<GamificationProgress?>(
      stream: firestoreService.streamGamificationProgress(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final progress = snapshot.data;
        if (progress == null) {
          return const Center(child: Text('No progress data'));
        }

        final earnedBadges = progress.getEarnedBadgeObjects();
        final availableBadges = progress.getAvailableBadgeObjects();

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Beautiful Gamification Stats Card with animations
            GamificationStatsCard(progress: progress),
            const SizedBox(height: 24),

            // Earned Badges
            Text(
              'Earned Badges',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            if (earnedBadges.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No badges earned yet. Keep going!'),
                ),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: earnedBadges.map((badge) {
                  return Card(
                    color: Colors.amber[100],
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Text(badge.iconEmoji, style: const TextStyle(fontSize: 40)),
                          const SizedBox(height: 4),
                          Text(
                            badge.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            badge.description,
                            style: const TextStyle(fontSize: 11),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            const SizedBox(height: 24),

            // Available Badges
            Text(
              'Available Badges',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            if (availableBadges.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('You\'ve earned all badges! 🎉'),
                ),
              )
            else
              ...availableBadges.map((badge) {
                return Card(
                  child: ListTile(
                    leading: Text(badge.iconEmoji, style: const TextStyle(fontSize: 32)),
                    title: Text(badge.name),
                    subtitle: Text(badge.description),
                    trailing: Text('${badge.pointsRequired} pts'),
                  ),
                );
              }),
          ],
        );
      },
    );
  }
}

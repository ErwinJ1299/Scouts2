import 'package:flutter/material.dart' hide Badge;
import '../models/gamification_progress.dart';

/// A beautiful card displaying gamification stats with animations
class GamificationStatsCard extends StatefulWidget {
  final GamificationProgress progress;
  
  const GamificationStatsCard({
    super.key,
    required this.progress,
  });

  @override
  State<GamificationStatsCard> createState() => _GamificationStatsCardState();
}

class _GamificationStatsCardState extends State<GamificationStatsCard> 
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ScaleTransition(
      scale: _scaleAnimation,
      child: Card(
        elevation: 4,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                colorScheme.primaryContainer,
                colorScheme.secondaryContainer,
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with motivational message
                _buildMotivationalHeader(context),
                const SizedBox(height: 20),
                
                // Stats Grid (Points, Streak, Level)
                _buildStatsGrid(context),
                const SizedBox(height: 20),
                
                // Progress to Next Level
                _buildLevelProgress(context),
                const SizedBox(height: 20),
                
                // Badges Section
                _buildBadgesSection(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMotivationalHeader(BuildContext context) {
    final message = _getMotivationalMessage();
    
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.3),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Text('🎯', style: TextStyle(fontSize: 24)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your Progress',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.black54,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatsGrid(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            context,
            icon: '⭐',
            label: 'Points',
            value: widget.progress.totalPoints.toString(),
            color: Colors.amber,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            context,
            icon: '🔥',
            label: 'Streak',
            value: '${widget.progress.currentStreak} days',
            color: Colors.deepOrange,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            context,
            icon: '📊',
            label: 'Level',
            value: widget.progress.level.toString(),
            color: Colors.blue,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required String icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(icon, style: const TextStyle(fontSize: 24)),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLevelProgress(BuildContext context) {
    final progress = widget.progress;
    final currentLevelPoints = (progress.level - 1) * 100;
    final nextLevelPoints = progress.level * 100;
    final pointsInLevel = progress.totalPoints - currentLevelPoints;
    final pointsNeeded = nextLevelPoints - currentLevelPoints;
    final progressValue = pointsInLevel / pointsNeeded;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Level ${progress.level} → ${progress.level + 1}',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '$pointsInLevel / $pointsNeeded pts',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.black54,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progressValue.clamp(0.0, 1.0),
              minHeight: 12,
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation<Color>(
                _getProgressColor(progressValue),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${(progressValue * 100).toInt()}% to next level',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.black54,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadgesSection(BuildContext context) {
    final allBadges = Badge.getAllBadges();
    final earnedBadges = widget.progress.earnedBadges;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🏆', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Text(
                'Achievements',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                '${earnedBadges.length}/${allBadges.length}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.black54,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: allBadges.map((badge) {
              final isEarned = earnedBadges.contains(badge.id);
              final canEarn = widget.progress.totalPoints >= badge.pointsRequired;
              
              return _buildBadgeItem(
                context,
                badge: badge,
                isEarned: isEarned,
                canEarn: canEarn,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildBadgeItem(
    BuildContext context, {
    required Badge badge,
    required bool isEarned,
    required bool canEarn,
  }) {
    return Tooltip(
      message: '${badge.name}\n${badge.description}\n${badge.pointsRequired} points',
      child: Container(
        width: 70,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isEarned 
              ? Colors.amber.withOpacity(0.1)
              : Colors.grey.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isEarned 
                ? Colors.amber 
                : canEarn 
                    ? Colors.orange.withOpacity(0.5)
                    : Colors.grey.withOpacity(0.3),
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Text(
              badge.iconEmoji,
              style: TextStyle(
                fontSize: 32,
                color: isEarned ? null : Colors.grey.withOpacity(0.3),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              badge.name.split(' ').first,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 10,
                fontWeight: isEarned ? FontWeight.bold : FontWeight.normal,
                color: isEarned ? Colors.black87 : Colors.black38,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (canEarn && !isEarned)
              Container(
                margin: const EdgeInsets.only(top: 4),
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.orange,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'NEW!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _getMotivationalMessage() {
    final progress = widget.progress;
    
    // Streak-based messages
    if (progress.currentStreak >= 30) {
      return "🌟 Incredible! 30-day streak! You're unstoppable!";
    } else if (progress.currentStreak >= 14) {
      return "🔥 Amazing! 2 weeks strong! Keep it up!";
    } else if (progress.currentStreak >= 7) {
      return "💪 Great job keeping your streak alive!";
    } else if (progress.currentStreak >= 3) {
      return "👏 Nice! You're building consistency!";
    }
    
    // Points-based messages
    if (progress.totalPoints >= 500) {
      return "🎯 You're a health superstar! 500+ points!";
    } else if (progress.totalPoints >= 200) {
      return "🚀 Fantastic progress! Keep going strong!";
    } else if (progress.totalPoints >= 100) {
      return "✨ You've earned 100 points! Amazing work!";
    } else if (progress.totalPoints >= 50) {
      return "🌱 You're growing! Halfway to 100 points!";
    }
    
    // Level-based messages
    if (progress.level >= 5) {
      return "👑 Level ${progress.level}! You're a health champion!";
    } else if (progress.level >= 3) {
      return "📈 Level ${progress.level}! Your dedication shows!";
    }
    
    // Default encouragement
    return "🌟 Every step counts! You've got this!";
  }

  Color _getProgressColor(double progress) {
    if (progress >= 0.8) {
      return Colors.green;
    } else if (progress >= 0.5) {
      return Colors.blue;
    } else if (progress >= 0.3) {
      return Colors.orange;
    } else {
      return Colors.grey;
    }
  }
}

import '../models/reading.dart';

/// AI-powered health insights service
/// Analyzes patient data and generates personalized recommendations
class HealthInsightsService {
  
  /// Generate comprehensive health insights from readings
  Future<HealthInsights> generateInsights({
    required List<Reading> readings,
    int? targetGlucoseMin,
    int? targetGlucoseMax,
    int? targetBpSystolic,
    int? targetBpDiastolic,
  }) async {
    if (readings.isEmpty) {
      return HealthInsights(
        overallScore: 0,
        insights: [
          HealthInsight(
            category: 'General',
            message: 'Start logging your health data to get personalized insights!',
            severity: 'info',
            icon: '📊',
          )
        ],
      );
    }

    final insights = <HealthInsight>[];
    
    // Analyze glucose
    final glucoseInsights = _analyzeGlucose(
      readings, 
      targetGlucoseMin, 
      targetGlucoseMax,
    );
    insights.addAll(glucoseInsights);
    
    // Analyze blood pressure
    final bpInsights = _analyzeBloodPressure(
      readings,
      targetBpSystolic,
      targetBpDiastolic,
    );
    insights.addAll(bpInsights);
    
    // Analyze activity
    final activityInsights = _analyzeActivity(readings);
    insights.addAll(activityInsights);
    
    // Calculate overall health score (0-100)
    final overallScore = _calculateHealthScore(
      readings,
      targetGlucoseMin,
      targetGlucoseMax,
      targetBpSystolic,
      targetBpDiastolic,
    );
    
    return HealthInsights(
      overallScore: overallScore,
      insights: insights,
      lastAnalyzed: DateTime.now(),
    );
  }
  
  /// Analyze glucose trends
  List<HealthInsight> _analyzeGlucose(
    List<Reading> readings,
    int? targetMin,
    int? targetMax,
  ) {
    final glucoseReadings = readings
        .where((r) => r.glucose != null)
        .map((r) => r.glucose!)
        .toList();
    
    if (glucoseReadings.isEmpty) return [];
    
    final insights = <HealthInsight>[];
    final avg = glucoseReadings.reduce((a, b) => a + b) / glucoseReadings.length;
    final trend = _calculateTrend(glucoseReadings);
    
    // High glucose warning
    if (avg > 140) {
      insights.add(HealthInsight(
        category: 'Glucose',
        message: '⚠️ Your average glucose is ${avg.toInt()} mg/dL. This is higher than recommended.',
        severity: 'high',
        icon: '🔴',
        recommendation: 'Consider reducing sugar intake and increasing physical activity. Consult your doctor.',
      ));
    }
    // Excellent control
    else if (avg >= 80 && avg <= 120) {
      insights.add(HealthInsight(
        category: 'Glucose',
        message: '✅ Excellent glucose control! Average: ${avg.toInt()} mg/dL',
        severity: 'low',
        icon: '🎉',
        recommendation: 'Keep up the great work with your diet and medication.',
      ));
    }
    // Good control
    else if (avg > 120 && avg <= 140) {
      insights.add(HealthInsight(
        category: 'Glucose',
        message: '👍 Good glucose control. Average: ${avg.toInt()} mg/dL',
        severity: 'medium',
        icon: '💛',
        recommendation: 'You\'re doing well. Monitor carb intake to improve further.',
      ));
    }
    
    // Trend analysis
    if (trend == 'increasing' && avg > 120) {
      insights.add(HealthInsight(
        category: 'Glucose Trend',
        message: '📈 Your glucose levels are trending upward',
        severity: 'medium',
        icon: '⬆️',
        recommendation: 'Review your diet and exercise routine. Consider consulting your doctor.',
      ));
    } else if (trend == 'decreasing' && avg < 100) {
      insights.add(HealthInsight(
        category: 'Glucose Trend',
        message: '📉 Great! Your glucose is improving',
        severity: 'low',
        icon: '⬇️',
        recommendation: 'Your efforts are paying off. Keep following your treatment plan.',
      ));
    }
    
    return insights;
  }
  
  /// Analyze blood pressure trends
  List<HealthInsight> _analyzeBloodPressure(
    List<Reading> readings,
    int? targetSystolic,
    int? targetDiastolic,
  ) {
    final bpReadings = readings.where((r) => 
      r.bpSystolic != null && r.bpDiastolic != null
    ).toList();
    
    if (bpReadings.isEmpty) return [];
    
    final insights = <HealthInsight>[];
    final avgSystolic = bpReadings.map((r) => r.bpSystolic!).reduce((a, b) => a + b) / bpReadings.length;
    final avgDiastolic = bpReadings.map((r) => r.bpDiastolic!).reduce((a, b) => a + b) / bpReadings.length;
    
    // Analyze Systolic BP
    if (avgSystolic >= 140) {
      insights.add(HealthInsight(
        category: 'Systolic BP',
        message: '🚨 High systolic pressure: ${avgSystolic.toInt()} mmHg',
        severity: 'high',
        icon: '🔴',
        recommendation: 'Systolic >140 requires immediate attention. Contact your doctor. Reduce salt and stress.',
      ));
    } else if (avgSystolic >= 130) {
      insights.add(HealthInsight(
        category: 'Systolic BP',
        message: '⚠️ Elevated systolic pressure: ${avgSystolic.toInt()} mmHg',
        severity: 'medium',
        icon: '🟡',
        recommendation: 'Systolic 130-139 is stage 1 hypertension. Focus on lifestyle changes.',
      ));
    } else if (avgSystolic < 120) {
      insights.add(HealthInsight(
        category: 'Systolic BP',
        message: '✅ Excellent systolic pressure: ${avgSystolic.toInt()} mmHg',
        severity: 'low',
        icon: '💚',
        recommendation: 'Systolic <120 is optimal. Keep up the great work!',
      ));
    }
    
    // Analyze Diastolic BP
    if (avgDiastolic >= 90) {
      insights.add(HealthInsight(
        category: 'Diastolic BP',
        message: '🚨 High diastolic pressure: ${avgDiastolic.toInt()} mmHg',
        severity: 'high',
        icon: '�',
        recommendation: 'Diastolic >90 requires immediate attention. Consult your doctor urgently.',
      ));
    } else if (avgDiastolic >= 80) {
      insights.add(HealthInsight(
        category: 'Diastolic BP',
        message: '⚠️ Elevated diastolic pressure: ${avgDiastolic.toInt()} mmHg',
        severity: 'medium',
        icon: '🟡',
        recommendation: 'Diastolic 80-89 is stage 1 hypertension. Monitor and improve diet.',
      ));
    } else if (avgDiastolic < 80) {
      insights.add(HealthInsight(
        category: 'Diastolic BP',
        message: '✅ Excellent diastolic pressure: ${avgDiastolic.toInt()} mmHg',
        severity: 'low',
        icon: '💚',
        recommendation: 'Diastolic <80 is optimal. Your heart health is good!',
      ));
    }
    
    return insights;
  }
  
  /// Analyze physical activity
  List<HealthInsight> _analyzeActivity(List<Reading> readings) {
    final stepsReadings = readings
        .where((r) => r.steps != null)
        .map((r) => r.steps!)
        .toList();
    
    if (stepsReadings.isEmpty) return [];
    
    final insights = <HealthInsight>[];
    final avgSteps = stepsReadings.reduce((a, b) => a + b) / stepsReadings.length;
    
    // Excellent activity
    if (avgSteps >= 10000) {
      insights.add(HealthInsight(
        category: 'Activity',
        message: '🏃 Amazing! You\'re averaging ${avgSteps.toInt()} steps per day',
        severity: 'low',
        icon: '🎉',
        recommendation: 'You\'re exceeding the 10,000 steps goal. Keep it up!',
      ));
    }
    // Good activity
    else if (avgSteps >= 7000) {
      insights.add(HealthInsight(
        category: 'Activity',
        message: '👟 Good activity level: ${avgSteps.toInt()} steps/day',
        severity: 'low',
        icon: '💚',
        recommendation: 'You\'re close to the 10,000 steps goal. Try adding a short evening walk.',
      ));
    }
    // Moderate activity
    else if (avgSteps >= 5000) {
      insights.add(HealthInsight(
        category: 'Activity',
        message: '🚶 Moderate activity: ${avgSteps.toInt()} steps/day',
        severity: 'medium',
        icon: '💛',
        recommendation: 'Try to increase to 7,000 steps. Take stairs instead of elevator.',
      ));
    }
    // Low activity
    else {
      insights.add(HealthInsight(
        category: 'Activity',
        message: '⚠️ Low activity detected: ${avgSteps.toInt()} steps/day',
        severity: 'high',
        icon: '🔴',
        recommendation: 'Aim for at least 5,000 steps. Start with a 10-minute walk after each meal.',
      ));
    }
    
    return insights;
  }
  
  /// Calculate trend direction
  String _calculateTrend(List<double> values) {
    if (values.length < 3) return 'stable';
    
    // Compare first half to second half
    final midPoint = values.length ~/ 2;
    final firstHalf = values.sublist(0, midPoint);
    final secondHalf = values.sublist(midPoint);
    
    final avgFirst = firstHalf.reduce((a, b) => a + b) / firstHalf.length;
    final avgSecond = secondHalf.reduce((a, b) => a + b) / secondHalf.length;
    
    final diff = ((avgSecond - avgFirst) / avgFirst * 100).abs();
    
    if (diff < 5) return 'stable';
    if (avgSecond > avgFirst) return 'increasing';
    return 'decreasing';
  }
  
  /// Calculate overall health score (0-100)
  int _calculateHealthScore(
    List<Reading> readings,
    int? targetGlucoseMin,
    int? targetGlucoseMax,
    int? targetBpSystolic,
    int? targetBpDiastolic,
  ) {
    if (readings.isEmpty) return 0;
    
    int score = 50; // Start at 50
    
    // Glucose score (max ±20 points)
    final glucoseReadings = readings.where((r) => r.glucose != null).toList();
    if (glucoseReadings.isNotEmpty) {
      final avgGlucose = glucoseReadings.map((r) => r.glucose!).reduce((a, b) => a + b) / glucoseReadings.length;
      if (avgGlucose >= 80 && avgGlucose <= 120) {
        score += 20; // Perfect
      } else if (avgGlucose > 120 && avgGlucose <= 140) {
        score += 10; // Good
      } else if (avgGlucose > 140) {
        score -= 10; // Poor
      }
    }
    
    // BP score (max ±15 points)
    final bpReadings = readings.where((r) => r.bpSystolic != null).toList();
    if (bpReadings.isNotEmpty) {
      final avgSystolic = bpReadings.map((r) => r.bpSystolic!).reduce((a, b) => a + b) / bpReadings.length;
      if (avgSystolic < 120) {
        score += 15; // Optimal
      } else if (avgSystolic >= 120 && avgSystolic < 130) {
        score += 8; // Good
      } else if (avgSystolic >= 140) {
        score -= 10; // High
      }
    }
    
    // Activity score (max ±15 points)
    final stepsReadings = readings.where((r) => r.steps != null).toList();
    if (stepsReadings.isNotEmpty) {
      final avgSteps = stepsReadings.map((r) => r.steps!).reduce((a, b) => a + b) / stepsReadings.length;
      if (avgSteps >= 10000) {
        score += 15; // Excellent
      } else if (avgSteps >= 7000) {
        score += 10; // Good
      } else if (avgSteps < 5000) {
        score -= 5; // Low
      }
    }
    
    // Clamp between 0-100
    return score.clamp(0, 100);
  }
}

/// Container for health insights
class HealthInsights {
  final int overallScore; // 0-100
  final List<HealthInsight> insights;
  final DateTime? lastAnalyzed;
  
  HealthInsights({
    required this.overallScore,
    required this.insights,
    this.lastAnalyzed,
  });
  
  /// Get color based on score
  String get scoreColor {
    if (overallScore >= 80) return 'green';
    if (overallScore >= 60) return 'yellow';
    return 'red';
  }
  
  /// Get rating text
  String get rating {
    if (overallScore >= 90) return 'Excellent';
    if (overallScore >= 75) return 'Very Good';
    if (overallScore >= 60) return 'Good';
    if (overallScore >= 40) return 'Fair';
    return 'Needs Improvement';
  }
}

/// Individual health insight
class HealthInsight {
  final String category; // 'Glucose', 'BP', 'Activity', etc.
  final String message; // Main insight text
  final String severity; // 'low', 'medium', 'high', 'info'
  final String icon; // Emoji icon
  final String? recommendation; // Actionable advice
  
  HealthInsight({
    required this.category,
    required this.message,
    required this.severity,
    required this.icon,
    this.recommendation,
  });
}

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../models/reading.dart';

/// Beautiful interactive line chart for glucose/BP trends
class HealthTrendChart extends StatefulWidget {
  final List<Reading> readings;
  final String dataType; // 'glucose', 'systolic', 'diastolic'
  final Color color;
  final String title;
  final String unit;

  const HealthTrendChart({
    super.key,
    required this.readings,
    required this.dataType,
    required this.color,
    required this.title,
    required this.unit,
  });

  @override
  State<HealthTrendChart> createState() => _HealthTrendChartState();
}

class _HealthTrendChartState extends State<HealthTrendChart> {
  int touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    if (widget.readings.isEmpty) {
      return Card(
        child: Container(
          height: 200,
          alignment: Alignment.center,
          child: Text(
            'No ${widget.title} data yet',
            style: TextStyle(color: Colors.grey[600]),
          ),
        ),
      );
    }

    final chartData = _prepareChartData();
    if (chartData.isEmpty) {
      return Card(
        child: Container(
          height: 200,
          alignment: Alignment.center,
          child: Text(
            'No ${widget.title} data available',
            style: TextStyle(color: Colors.grey[600]),
          ),
        ),
      );
    }

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _getIcon(),
                  color: widget.color,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  widget.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                _buildStatsSummary(chartData),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  lineTouchData: LineTouchData(
                    enabled: true,
                    touchCallback: (FlTouchEvent event, LineTouchResponse? touchResponse) {
                      setState(() {
                        if (touchResponse == null || touchResponse.lineBarSpots == null) {
                          touchedIndex = -1;
                          return;
                        }
                        touchedIndex = touchResponse.lineBarSpots!.first.spotIndex;
                      });
                    },
                    touchTooltipData: LineTouchTooltipData(
                      tooltipBgColor: widget.color.withOpacity(0.8),
                      getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
                        return touchedBarSpots.map((barSpot) {
                          final flSpot = barSpot;
                          final reading = widget.readings[flSpot.x.toInt()];
                          return LineTooltipItem(
                            '${flSpot.y.toInt()} ${widget.unit}\n${DateFormat('MMM dd, HH:mm').format(reading.createdAt)}',
                            const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          );
                        }).toList();
                      },
                    ),
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: _calculateInterval(chartData),
                    getDrawingHorizontalLine: (value) {
                      return FlLine(
                        color: Colors.grey[300],
                        strokeWidth: 1,
                      );
                    },
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        interval: 1,
                        getTitlesWidget: (value, meta) {
                          if (value.toInt() >= widget.readings.length) {
                            return const Text('');
                          }
                          final reading = widget.readings[value.toInt()];
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              DateFormat('dd').format(reading.createdAt),
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 10,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: _calculateInterval(chartData),
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toInt().toString(),
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 10,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(
                    show: true,
                    border: Border.all(color: Colors.grey[300]!, width: 1),
                  ),
                  minX: 0,
                  maxX: (widget.readings.length - 1).toDouble(),
                  minY: _getMinY(chartData),
                  maxY: _getMaxY(chartData),
                  lineBarsData: [
                    LineChartBarData(
                      spots: chartData,
                      isCurved: true,
                      color: widget.color,
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, barData, index) {
                          return FlDotCirclePainter(
                            radius: index == touchedIndex ? 6 : 4,
                            color: widget.color,
                            strokeWidth: index == touchedIndex ? 2 : 0,
                            strokeColor: Colors.white,
                          );
                        },
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        color: widget.color.withOpacity(0.1),
                      ),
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

  List<FlSpot> _prepareChartData() {
    final List<FlSpot> spots = [];
    for (int i = 0; i < widget.readings.length; i++) {
      final reading = widget.readings[i];
      double? value;

      switch (widget.dataType) {
        case 'glucose':
          value = reading.glucose;
          break;
        case 'systolic':
          value = reading.bpSystolic?.toDouble();
          break;
        case 'diastolic':
          value = reading.bpDiastolic?.toDouble();
          break;
      }

      if (value != null) {
        spots.add(FlSpot(i.toDouble(), value));
      }
    }
    return spots;
  }

  Widget _buildStatsSummary(List<FlSpot> data) {
    if (data.isEmpty) return const SizedBox.shrink();

    final values = data.map((spot) => spot.y).toList();
    final avg = values.reduce((a, b) => a + b) / values.length;
    final min = values.reduce((a, b) => a < b ? a : b);
    final max = values.reduce((a, b) => a > b ? a : b);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          'Avg: ${avg.toInt()} ${widget.unit}',
          style: TextStyle(
            fontSize: 11,
            color: widget.color,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          '${min.toInt()}-${max.toInt()} ${widget.unit}',
          style: TextStyle(
            fontSize: 10,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  IconData _getIcon() {
    switch (widget.dataType) {
      case 'glucose':
        return Icons.bloodtype;
      case 'systolic':
      case 'diastolic':
        return Icons.favorite;
      default:
        return Icons.show_chart;
    }
  }

  double _getMinY(List<FlSpot> data) {
    if (data.isEmpty) return 0;
    final values = data.map((spot) => spot.y).toList();
    final min = values.reduce((a, b) => a < b ? a : b);
    return (min - 20).floorToDouble();
  }

  double _getMaxY(List<FlSpot> data) {
    if (data.isEmpty) return 100;
    final values = data.map((spot) => spot.y).toList();
    final max = values.reduce((a, b) => a > b ? a : b);
    return (max + 20).ceilToDouble();
  }

  double _calculateInterval(List<FlSpot> data) {
    if (data.isEmpty) return 20;
    final range = _getMaxY(data) - _getMinY(data);
    return (range / 4).ceilToDouble();
  }
}

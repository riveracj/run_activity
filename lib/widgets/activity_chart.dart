import 'package:flutter/material.dart';
import '../models/activity.dart';

class ActivityChart extends StatelessWidget {
  final List<Activity> activities;
  final String title;
  final ChartType chartType;

  const ActivityChart({
    super.key,
    required this.activities,
    required this.title,
    required this.chartType,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: _buildChart(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChart(BuildContext context) {
    if (activities.isEmpty) {
      return const Center(
        child: Text(
          'No data available',
          style: TextStyle(
            color: Colors.grey,
            fontSize: 14,
          ),
        ),
      );
    }

    switch (chartType) {
      case ChartType.distanceOverTime:
        return _buildDistanceChart();
      case ChartType.activityTypes:
        return _buildActivityTypesChart();
      case ChartType.weeklyProgress:
        return _buildWeeklyProgressChart();
    }
  }

  Widget _buildDistanceChart() {
    final sortedActivities = List<Activity>.from(activities);
    sortedActivities.sort((a, b) => a.date.compareTo(b.date));

    final maxDistance = sortedActivities.isNotEmpty
        ? sortedActivities.map((a) => a.distance).reduce((a, b) => a > b ? a : b)
        : 0.0;

    return CustomPaint(
      size: const Size(double.infinity, 200),
      painter: DistanceChartPainter(
        activities: sortedActivities,
        maxDistance: maxDistance,
      ),
    );
  }

  Widget _buildActivityTypesChart() {
    final typeCounts = <ActivityType, int>{};
    for (final activity in activities) {
      typeCounts[activity.type] = (typeCounts[activity.type] ?? 0) + 1;
    }

    final total = activities.length;
    if (total == 0) return const SizedBox.shrink();

    return Column(
      children: typeCounts.entries.map((entry) {
        final percentage = (entry.value / total) * 100;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Icon(
                entry.key.icon,
                size: 20,
                color: _getActivityTypeColor(entry.key),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  entry.key.displayName,
                  style: const TextStyle(fontSize: 14),
                ),
              ),
              Text(
                '${entry.value} (${percentage.toStringAsFixed(1)}%)',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildWeeklyProgressChart() {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final weekDays = List.generate(7, (index) => weekStart.add(Duration(days: index)));

    final dailyData = <DateTime, double>{};
    for (final day in weekDays) {
      final dayStart = DateTime(day.year, day.month, day.day);
      final dayEnd = dayStart.add(const Duration(days: 1));
      
      final dayActivities = activities.where((activity) =>
          activity.date.isAfter(dayStart) && activity.date.isBefore(dayEnd));
      
      dailyData[day] = dayActivities.fold(0.0, (sum, activity) => sum + activity.distance);
    }

    final maxDistance = dailyData.values.isNotEmpty
        ? dailyData.values.reduce((a, b) => a > b ? a : b)
        : 0.0;

    return CustomPaint(
      size: const Size(double.infinity, 200),
      painter: WeeklyProgressPainter(
        dailyData: dailyData,
        maxDistance: maxDistance,
      ),
    );
  }

  Color _getActivityTypeColor(ActivityType type) {
    switch (type) {
      case ActivityType.run:
        return Colors.red;
      case ActivityType.bike:
        return Colors.green;
      case ActivityType.walk:
        return Colors.blue;
      case ActivityType.hike:
        return Colors.orange;
      case ActivityType.drive:
        return Colors.purple;
    }
  }
}

enum ChartType {
  distanceOverTime,
  activityTypes,
  weeklyProgress,
}

class DistanceChartPainter extends CustomPainter {
  final List<Activity> activities;
  final double maxDistance;

  DistanceChartPainter({
    required this.activities,
    required this.maxDistance,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (activities.isEmpty) return;

    final paint = Paint()
      ..color = Colors.blue[600]!
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final fillPaint = Paint()
      ..color = Colors.blue[600]!.withOpacity(0.2)
      ..style = PaintingStyle.fill;

    final path = Path();
    final fillPath = Path();

    final stepX = size.width / (activities.length - 1);
    final scaleY = maxDistance > 0 ? size.height / maxDistance : 0;

    for (int i = 0; i < activities.length; i++) {
      final x = i * stepX;
      final y = size.height - (activities[i].distance * scaleY);

      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }

    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, paint);

    // Draw data points
    final pointPaint = Paint()
      ..color = Colors.blue[600]!
      ..style = PaintingStyle.fill;

    for (int i = 0; i < activities.length; i++) {
      final x = i * stepX;
      final y = size.height - (activities[i].distance * scaleY);
      canvas.drawCircle(Offset(x, y), 4, pointPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class WeeklyProgressPainter extends CustomPainter {
  final Map<DateTime, double> dailyData;
  final double maxDistance;

  WeeklyProgressPainter({
    required this.dailyData,
    required this.maxDistance,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (dailyData.isEmpty) return;

    final sortedDays = dailyData.keys.toList()..sort();
    final barWidth = size.width / 7;
    final scaleY = maxDistance > 0 ? size.height / maxDistance : 0;

    final paint = Paint()
      ..color = Colors.blue[600]!
      ..style = PaintingStyle.fill;

    for (int i = 0; i < sortedDays.length; i++) {
      final day = sortedDays[i];
      final distance = dailyData[day]!;
      final barHeight = distance * scaleY;
      
      final x = i * barWidth + barWidth * 0.1;
      final y = size.height - barHeight;
      final width = barWidth * 0.8;

      final rect = Rect.fromLTWH(x, y, width, barHeight);
      canvas.drawRect(rect, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

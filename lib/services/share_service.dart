import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/activity.dart';

class ShareService {
  static ShareService? _instance;
  static ShareService get instance => _instance ??= ShareService._();
  
  ShareService._();

  Future<void> shareActivity(Activity activity) async {
    final shareText = _generateActivityShareText(activity);
    await Clipboard.setData(ClipboardData(text: shareText));
    
    // Note: In a real app, you would use share_plus package for native sharing
    // For now, we'll copy to clipboard and show a snackbar
  }

  Future<void> shareStatistics({
    required double totalDistance,
    required Duration totalDuration,
    required int totalActivities,
    required ActivityType? favoriteType,
  }) async {
    final shareText = _generateStatsShareText(
      totalDistance,
      totalDuration,
      totalActivities,
      favoriteType,
    );
    await Clipboard.setData(ClipboardData(text: shareText));
  }

  Future<void> shareAchievement(String achievementTitle, String achievementDescription) async {
    final shareText = _generateAchievementShareText(achievementTitle, achievementDescription);
    await Clipboard.setData(ClipboardData(text: shareText));
  }

  String _generateActivityShareText(Activity activity) {
    final distance = activity.distance.toStringAsFixed(1);
    final duration = activity.formattedDuration;
    final pace = activity.formattedPace;
    final date = _formatDate(activity.date);
    
    return '''
🏃‍♂️ Just completed a ${activity.type.displayName.toLowerCase()}!

📏 Distance: $distance km
⏱️ Duration: $duration
🏃‍♂️ Pace: $pace
📅 Date: $date

Tracked with RunApp - Your fitness companion! 💪

#RunApp #Fitness #${activity.type.displayName} #Health
''';
  }

  String _generateStatsShareText(
    double totalDistance,
    Duration totalDuration,
    int totalActivities,
    ActivityType? favoriteType,
  ) {
    final distance = totalDistance.toStringAsFixed(1);
    final hours = totalDuration.inHours;
    final minutes = totalDuration.inMinutes % 60;
    final duration = hours > 0 ? '${hours}h ${minutes}m' : '${minutes}m';
    final favorite = favoriteType?.displayName ?? 'Various';
    
    return '''
📊 My RunApp Statistics!

🏃‍♂️ Total Activities: $totalActivities
📏 Total Distance: $distance km
⏱️ Total Time: $duration
❤️ Favorite Activity: $favorite

Keep pushing your limits with RunApp! 💪

#RunApp #Fitness #Statistics #Health #Progress
''';
  }

  String _generateAchievementShareText(String title, String description) {
    return '''
🏆 Achievement Unlocked!

🎯 $title
📝 $description

Celebrating progress with RunApp! 💪

#RunApp #Achievement #Fitness #Health #Progress
''';
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  void showShareSuccessSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.green[600],
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void showShareErrorSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red[600],
        duration: const Duration(seconds: 3),
      ),
    );
  }
}

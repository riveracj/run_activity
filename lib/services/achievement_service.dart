import '../models/activity.dart';

enum AchievementType {
  firstRun,
  distanceMilestone,
  streak,
  activityType,
  personalRecord,
}

class Achievement {
  final String id;
  final String title;
  final String description;
  final AchievementType type;
  final String icon;
  final bool isUnlocked;
  final DateTime? unlockedAt;
  final Map<String, dynamic>? metadata;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.icon,
    this.isUnlocked = false,
    this.unlockedAt,
    this.metadata,
  });

  Achievement copyWith({
    bool? isUnlocked,
    DateTime? unlockedAt,
    Map<String, dynamic>? metadata,
  }) {
    return Achievement(
      id: id,
      title: title,
      description: description,
      type: type,
      icon: icon,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      metadata: metadata ?? this.metadata,
    );
  }
}

class AchievementService {
  static AchievementService? _instance;
  static AchievementService get instance => _instance ??= AchievementService._();
  
  AchievementService._();

  final List<Achievement> _allAchievements = [
    // First Activity Achievements
    Achievement(
      id: 'first_activity',
      title: 'Getting Started',
      description: 'Complete your first activity',
      type: AchievementType.firstRun,
      icon: '🎯',
    ),
    Achievement(
      id: 'first_run',
      title: 'First Steps',
      description: 'Complete your first run',
      type: AchievementType.activityType,
      icon: '🏃‍♂️',
      metadata: {'activity_type': 'run'},
    ),
    Achievement(
      id: 'first_bike',
      title: 'Wheels in Motion',
      description: 'Complete your first bike ride',
      type: AchievementType.activityType,
      icon: '🚴‍♂️',
      metadata: {'activity_type': 'bike'},
    ),
    Achievement(
      id: 'first_walk',
      title: 'Taking a Walk',
      description: 'Complete your first walk',
      type: AchievementType.activityType,
      icon: '🚶‍♂️',
      metadata: {'activity_type': 'walk'},
    ),
    Achievement(
      id: 'first_hike',
      title: 'Mountain Explorer',
      description: 'Complete your first hike',
      type: AchievementType.activityType,
      icon: '🥾',
      metadata: {'activity_type': 'hike'},
    ),
    Achievement(
      id: 'first_drive',
      title: 'On the Road',
      description: 'Record your first drive',
      type: AchievementType.activityType,
      icon: '🚗',
      metadata: {'activity_type': 'drive'},
    ),

    // Distance Milestones
    Achievement(
      id: 'distance_5k',
      title: '5K Master',
      description: 'Run a total of 5 kilometers',
      type: AchievementType.distanceMilestone,
      icon: '🏅',
      metadata: {'distance_km': 5},
    ),
    Achievement(
      id: 'distance_10k',
      title: '10K Champion',
      description: 'Run a total of 10 kilometers',
      type: AchievementType.distanceMilestone,
      icon: '🥇',
      metadata: {'distance_km': 10},
    ),
    Achievement(
      id: 'distance_25k',
      title: 'Quarter Marathon',
      description: 'Run a total of 25 kilometers',
      type: AchievementType.distanceMilestone,
      icon: '🏆',
      metadata: {'distance_km': 25},
    ),
    Achievement(
      id: 'distance_50k',
      title: 'Half Marathon',
      description: 'Run a total of 50 kilometers',
      type: AchievementType.distanceMilestone,
      icon: '💎',
      metadata: {'distance_km': 50},
    ),
    Achievement(
      id: 'distance_100k',
      title: 'Century Club',
      description: 'Run a total of 100 kilometers',
      type: AchievementType.distanceMilestone,
      icon: '👑',
      metadata: {'distance_km': 100},
    ),

    // Activity Count Achievements
    Achievement(
      id: 'activities_10',
      title: 'Getting in Shape',
      description: 'Complete 10 activities',
      type: AchievementType.activityType,
      icon: '💪',
      metadata: {'count': 10},
    ),
    Achievement(
      id: 'activities_25',
      title: 'Consistent Performer',
      description: 'Complete 25 activities',
      type: AchievementType.activityType,
      icon: '🔥',
      metadata: {'count': 25},
    ),
    Achievement(
      id: 'activities_50',
      title: 'Fitness Enthusiast',
      description: 'Complete 50 activities',
      type: AchievementType.activityType,
      icon: '⭐',
      metadata: {'count': 50},
    ),
    Achievement(
      id: 'activities_100',
      title: 'Fitness Legend',
      description: 'Complete 100 activities',
      type: AchievementType.activityType,
      icon: '🌟',
      metadata: {'count': 100},
    ),

    // Streak Achievements
    Achievement(
      id: 'streak_3',
      title: 'Getting Started',
      description: 'Complete activities for 3 consecutive days',
      type: AchievementType.streak,
      icon: '🔥',
      metadata: {'days': 3},
    ),
    Achievement(
      id: 'streak_7',
      title: 'Week Warrior',
      description: 'Complete activities for 7 consecutive days',
      type: AchievementType.streak,
      icon: '⚡',
      metadata: {'days': 7},
    ),
    Achievement(
      id: 'streak_14',
      title: 'Two Week Champion',
      description: 'Complete activities for 14 consecutive days',
      type: AchievementType.streak,
      icon: '💥',
      metadata: {'days': 14},
    ),
    Achievement(
      id: 'streak_30',
      title: 'Monthly Master',
      description: 'Complete activities for 30 consecutive days',
      type: AchievementType.streak,
      icon: '🏆',
      metadata: {'days': 30},
    ),
  ];

  List<Achievement> get allAchievements => List.unmodifiable(_allAchievements);

  List<Achievement> get unlockedAchievements {
    return _allAchievements.where((achievement) => achievement.isUnlocked).toList();
  }

  List<Achievement> get lockedAchievements {
    return _allAchievements.where((achievement) => !achievement.isUnlocked).toList();
  }

  Future<void> checkAndUnlockAchievements(List<Activity> activities) async {
    final unlockedAchievements = <String>[];
    
    for (final achievement in _allAchievements) {
      if (achievement.isUnlocked) continue;

      bool shouldUnlock = false;

      switch (achievement.type) {
        case AchievementType.firstRun:
          shouldUnlock = activities.isNotEmpty;
          break;
          
        case AchievementType.activityType:
          if (achievement.metadata?['activity_type'] != null) {
            final targetType = achievement.metadata!['activity_type'] as String;
            shouldUnlock = activities.any((activity) => 
              activity.type.name == targetType);
          } else if (achievement.metadata?['count'] != null) {
            final targetCount = achievement.metadata!['count'] as int;
            shouldUnlock = activities.length >= targetCount;
          }
          break;
          
        case AchievementType.distanceMilestone:
          if (achievement.metadata?['distance_km'] != null) {
            final targetDistance = achievement.metadata!['distance_km'] as double;
            final totalDistance = activities.fold(0.0, (sum, activity) => sum + activity.distance);
            shouldUnlock = totalDistance >= targetDistance;
          }
          break;
          
        case AchievementType.streak:
          if (achievement.metadata?['days'] != null) {
            final targetDays = achievement.metadata!['days'] as int;
            shouldUnlock = _calculateCurrentStreak(activities) >= targetDays;
          }
          break;
          
        case AchievementType.personalRecord:
          // Implement PR logic based on specific metrics
          break;
      }

      if (shouldUnlock) {
        unlockedAchievements.add(achievement.id);
      }
    }

    // Update unlocked achievements
    for (final achievementId in unlockedAchievements) {
      final index = _allAchievements.indexWhere((a) => a.id == achievementId);
      if (index != -1) {
        _allAchievements[index] = _allAchievements[index].copyWith(
          isUnlocked: true,
          unlockedAt: DateTime.now(),
        );
      }
    }
  }

  int _calculateCurrentStreak(List<Activity> activities) {
    if (activities.isEmpty) return 0;

    final sortedActivities = List<Activity>.from(activities);
    sortedActivities.sort((a, b) => b.date.compareTo(a.date));

    final today = DateTime.now();
    final todayStart = DateTime(today.year, today.month, today.day);
    
    int streak = 0;
    DateTime currentDate = todayStart;

    for (final activity in sortedActivities) {
      final activityDate = DateTime(activity.date.year, activity.date.month, activity.date.day);
      
      if (activityDate == currentDate) {
        streak++;
        currentDate = currentDate.subtract(const Duration(days: 1));
      } else if (activityDate.isBefore(currentDate)) {
        // Gap in streak, check if it's just one day
        final daysDiff = currentDate.difference(activityDate).inDays;
        if (daysDiff == 1) {
          streak++;
          currentDate = activityDate;
        } else {
          break; // Streak broken
        }
      }
    }

    return streak;
  }

  double get completionPercentage {
    final unlockedCount = unlockedAchievements.length;
    final totalCount = _allAchievements.length;
    return totalCount > 0 ? (unlockedCount / totalCount) * 100 : 0;
  }
}

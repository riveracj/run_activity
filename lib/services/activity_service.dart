import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/activity.dart';

class ActivityService {
  static const String _activitiesKey = 'activities';
  static ActivityService? _instance;
  static ActivityService get instance => _instance ??= ActivityService._();
  
  ActivityService._();

  List<Activity> _activities = [];
  List<Activity> get activities => List.unmodifiable(_activities);

  Future<void> loadActivities() async {
    final prefs = await SharedPreferences.getInstance();
    final activitiesJson = prefs.getStringList(_activitiesKey) ?? [];
    _activities = activitiesJson
        .map((json) => Activity.fromJson(jsonDecode(json)))
        .toList();
  }

  Future<void> saveActivities() async {
    final prefs = await SharedPreferences.getInstance();
    final activitiesJson = _activities
        .map((activity) => jsonEncode(activity.toJson()))
        .toList();
    await prefs.setStringList(_activitiesKey, activitiesJson);
  }

  Future<void> addActivity(Activity activity) async {
    _activities.add(activity);
    await saveActivities();
  }

  Future<void> updateActivity(Activity activity) async {
    final index = _activities.indexWhere((a) => a.id == activity.id);
    if (index != -1) {
      _activities[index] = activity;
      await saveActivities();
    }
  }

  Future<void> deleteActivity(String id) async {
    _activities.removeWhere((activity) => activity.id == id);
    await saveActivities();
  }

  List<Activity> getActivitiesByType(ActivityType type) {
    return _activities.where((activity) => activity.type == type).toList();
  }

  List<Activity> getRecentActivities({int limit = 10}) {
    final sortedActivities = List<Activity>.from(_activities);
    sortedActivities.sort((a, b) => b.date.compareTo(a.date));
    return sortedActivities.take(limit).toList();
  }

  double getTotalDistance() {
    return _activities.fold(0.0, (sum, activity) => sum + activity.distance);
  }

  Duration getTotalDuration() {
    return _activities.fold(
      Duration.zero,
      (sum, activity) => sum + activity.duration,
    );
  }

  int getTotalActivities() {
    return _activities.length;
  }

  ActivityType? getFavoriteActivityType() {
    if (_activities.isEmpty) return null;
    
    final typeCounts = <ActivityType, int>{};
    for (final activity in _activities) {
      typeCounts[activity.type] = (typeCounts[activity.type] ?? 0) + 1;
    }
    
    return typeCounts.entries
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;
  }

  Map<ActivityType, int> getActivityTypeCounts() {
    final counts = <ActivityType, int>{};
    for (final activity in _activities) {
      counts[activity.type] = (counts[activity.type] ?? 0) + 1;
    }
    return counts;
  }
}

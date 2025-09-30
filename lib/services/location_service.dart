import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

class LocationService {
  static LocationService? _instance;
  static LocationService get instance => _instance ??= LocationService._();
  
  LocationService._();

  StreamController<Position>? _positionController;
  StreamSubscription<Position>? _positionSubscription;
  List<LatLng> _route = [];
  Position? _currentPosition;
  bool _isTracking = false;

  Stream<Position> get positionStream => _positionController!.stream;
  List<LatLng> get route => List.unmodifiable(_route);
  Position? get currentPosition => _currentPosition;
  bool get isTracking => _isTracking;

  Future<bool> requestLocationPermission() async {
    final status = await Permission.location.request();
    return status == PermissionStatus.granted;
  }

  Future<bool> isLocationEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  Future<Position?> getCurrentLocation() async {
    try {
      if (!await requestLocationPermission()) {
        throw Exception('Location permission denied. Please enable location permissions in settings.');
      }

      if (!await isLocationEnabled()) {
        throw Exception('Location services are disabled. Please enable GPS in settings.');
      }

      print('Attempting to get current location...');
      
      // Try high accuracy first
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 15),
      );
      
      print('Location found: ${position.latitude}, ${position.longitude}');
      _currentPosition = position;
      return position;
    } catch (e) {
      print('Error getting current location with high accuracy: $e');
      // Try with lower accuracy if high accuracy fails
      try {
        print('Trying medium accuracy...');
        final position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.medium,
          timeLimit: const Duration(seconds: 10),
        );
        print('Location found with medium accuracy: ${position.latitude}, ${position.longitude}');
        _currentPosition = position;
        return position;
      } catch (e2) {
        print('Error getting location with medium accuracy: $e2');
        // Try with low accuracy as last resort
        try {
          print('Trying low accuracy...');
          final position = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.low,
            timeLimit: const Duration(seconds: 5),
          );
          print('Location found with low accuracy: ${position.latitude}, ${position.longitude}');
          _currentPosition = position;
          return position;
        } catch (e3) {
          print('All location attempts failed: $e3');
          return null;
        }
      }
    }
  }

  Future<void> startTracking() async {
    if (_isTracking) return;

    try {
      if (!await requestLocationPermission()) {
        throw Exception('Location permission denied');
      }

      if (!await isLocationEnabled()) {
        throw Exception('Location services are disabled');
      }

      // Initialize foreground task
      await _initForegroundTask();
      
      // Start foreground service
      await FlutterForegroundTask.startService(
        notificationTitle: 'Run Activity Tracking',
        notificationText: 'Tracking your activity in progress...',
        callback: startCallback,
      );
      
      // Enable wake lock to prevent phone sleep
      await WakelockPlus.enable();

      _positionController = StreamController<Position>.broadcast();
      _route.clear();

      _positionSubscription = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 5, // Update every 5 meters
        ),
      ).listen(
        (Position position) {
          _currentPosition = position;
          _route.add(LatLng(position.latitude, position.longitude));
          _positionController!.add(position);
          
          // Update foreground notification with distance
          _updateForegroundNotification();
        },
        onError: (error) {
          print('Error in position stream: $error');
        },
      );

      _isTracking = true;
    } catch (e) {
      print('Error starting location tracking: $e');
      rethrow;
    }
  }
  
  Future<void> _initForegroundTask() async {
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'run_activity_tracking',
        channelName: 'Activity Tracking',
        channelDescription: 'This notification appears when tracking your activity.',
        channelImportance: NotificationChannelImportance.LOW,
        priority: NotificationPriority.LOW,
      ),
      iosNotificationOptions: const IOSNotificationOptions(
        showNotification: true,
        playSound: false,
      ),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.repeat(5000),
        autoRunOnBoot: false,
        allowWakeLock: true,
        allowWifiLock: false,
      ),
    );
  }
  
  void _updateForegroundNotification() {
    final distance = calculateTotalDistance();
    final routePoints = _route.length;
    
    FlutterForegroundTask.updateService(
      notificationTitle: 'Activity Tracking',
      notificationText: '${distance.toStringAsFixed(2)} km • $routePoints points tracked',
    );
  }

  Future<void> stopTracking() async {
    _positionSubscription?.cancel();
    _positionController?.close();
    _positionSubscription = null;
    _positionController = null;
    _isTracking = false;
    
    // Stop foreground service
    await FlutterForegroundTask.stopService();
    
    // Disable wake lock
    await WakelockPlus.disable();
  }

  double calculateTotalDistance() {
    if (_route.length < 2) return 0.0;

    double totalDistance = 0.0;
    for (int i = 1; i < _route.length; i++) {
      totalDistance += Geolocator.distanceBetween(
        _route[i - 1].latitude,
        _route[i - 1].longitude,
        _route[i].latitude,
        _route[i].longitude,
      );
    }
    return totalDistance / 1000; // Convert to kilometers
  }

  LatLng? getStartLocation() {
    return _route.isNotEmpty ? _route.first : null;
  }

  LatLng? getEndLocation() {
    return _route.isNotEmpty ? _route.last : null;
  }

  void clearRoute() {
    _route.clear();
  }
}

// Foreground task callback handler
@pragma('vm:entry-point')
void startCallback() {
  FlutterForegroundTask.setTaskHandler(LocationTaskHandler());
}

// Task handler for foreground service
class LocationTaskHandler extends TaskHandler {
  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    print('Background task started at $timestamp');
  }

  @override
  void onRepeatEvent(DateTime timestamp) {
    // This runs every 5 seconds (as configured)
    print('Background task running at $timestamp');
  }

  @override
  Future<void> onDestroy(DateTime timestamp) async {
    print('Background task stopped at $timestamp');
  }
}

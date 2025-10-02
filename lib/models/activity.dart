import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

enum ActivityType {
  run,
  bike,
  walk,
  hike,
  drive,
}

extension ActivityTypeExtension on ActivityType {
  String get displayName {
    switch (this) {
      case ActivityType.run:
        return 'Run';
      case ActivityType.bike:
        return 'Bike';
      case ActivityType.walk:
        return 'Walk';
      case ActivityType.hike:
        return 'Hike';
      case ActivityType.drive:
        return 'Drive';
    }
  }

  IconData get icon {
    switch (this) {
      case ActivityType.run:
        return Icons.directions_run;
      case ActivityType.bike:
        return Icons.directions_bike;
      case ActivityType.walk:
        return Icons.directions_walk;
      case ActivityType.hike:
        return Icons.hiking;
      case ActivityType.drive:
        return Icons.directions_car;
    }
  }
}

class Activity {
  final String id;
  final String title;
  final DateTime date;
  final double distance; // in kilometers
  final Duration duration;
  final ActivityType type;
  final String description;
  final List<LatLng> route; // GPS route points
  final LatLng? startLocation;
  final LatLng? endLocation;

  Activity({
    required this.id,
    required this.title,
    required this.date,
    required this.distance,
    required this.duration,
    required this.type,
    this.description = '',
    this.route = const [],
    this.startLocation,
    this.endLocation,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'date': date.millisecondsSinceEpoch,
      'distance': distance,
      'duration': duration.inMinutes,
      'type': type.index,
      'description': description,
      'route': route.map((point) => {'latitude': point.latitude, 'longitude': point.longitude}).toList(),
      'startLocation': startLocation != null 
          ? {'latitude': startLocation!.latitude, 'longitude': startLocation!.longitude}
          : null,
      'endLocation': endLocation != null 
          ? {'latitude': endLocation!.latitude, 'longitude': endLocation!.longitude}
          : null,
    };
  }

  factory Activity.fromJson(Map<String, dynamic> json) {
    List<LatLng> route = [];
    if (json['route'] != null) {
      route = (json['route'] as List)
          .map((point) => LatLng(point['latitude'], point['longitude']))
          .toList();
    }

    LatLng? startLocation;
    if (json['startLocation'] != null) {
      startLocation = LatLng(
        json['startLocation']['latitude'],
        json['startLocation']['longitude'],
      );
    }

    LatLng? endLocation;
    if (json['endLocation'] != null) {
      endLocation = LatLng(
        json['endLocation']['latitude'],
        json['endLocation']['longitude'],
      );
    }

    return Activity(
      id: json['id'],
      title: json['title'],
      date: DateTime.fromMillisecondsSinceEpoch(json['date']),
      distance: json['distance'].toDouble(),
      duration: Duration(minutes: json['duration']),
      type: ActivityType.values[json['type']],
      description: json['description'] ?? '',
      route: route,
      startLocation: startLocation,
      endLocation: endLocation,
    );
  }

  double get pace {
    if (distance == 0) return 0;
    return duration.inMinutes / distance;
  }

  String get formattedPace {
    final minutes = pace.floor();
    final seconds = ((pace - minutes) * 60).round();
    return '${minutes}:${seconds.toString().padLeft(2, '0')} min/km';
  }

  String get formattedDuration {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}m';
  }
}

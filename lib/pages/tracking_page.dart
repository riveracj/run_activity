import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart' as geo;
import 'package:intl/intl.dart';
import 'dart:async';
import '../models/activity.dart';
import '../services/location_service.dart';
import '../services/activity_service.dart';

class TrackingPage extends StatefulWidget {
  final ActivityType activityType;
  
  const TrackingPage({super.key, required this.activityType});

  @override
  State<TrackingPage> createState() => _TrackingPageState();
}

class _TrackingPageState extends State<TrackingPage> {
  final LocationService _locationService = LocationService.instance;
  final ActivityService _activityService = ActivityService.instance;
  
  Timer? _timer;
  Duration _elapsedTime = Duration.zero;
  double _currentDistance = 0.0;
  bool _isTracking = false;
  bool _isPaused = false;
  geo.Position? _currentPosition;
  
  String _title = '';

  bool _locationInitialized = false;

  @override
  void initState() {
    super.initState();
    _title = '${widget.activityType.displayName} - ${DateFormat('MMM dd, yyyy').format(DateTime.now())}';
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_locationInitialized) {
      _locationInitialized = true;
      _initializeLocation();
    }
  }

  Future<void> _initializeLocation() async {
    try {
      // Show loading indicator
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Getting your location...'),
            duration: Duration(seconds: 2),
          ),
        );
      }
      
      // Get current location first
      final position = await _locationService.getCurrentLocation();
      if (position != null) {
        setState(() {
          _currentPosition = position;
        });
        _updateMap(position);
        
        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Location found!'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 1),
            ),
          );
        }
      } else {
        throw Exception('Unable to get location');
      }
    } catch (e) {
      print('Error initializing location: $e');
      // Show error to user
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Location error: $e'),
            backgroundColor: Colors.red,
            action: SnackBarAction(
              label: 'Retry',
              textColor: Colors.white,
              onPressed: _initializeLocation,
            ),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    if (_isTracking) {
      _locationService.stopTracking();
    }
    super.dispose();
  }

  void _startTracking() async {
    try {
      await _locationService.startTracking();
      setState(() {
        _isTracking = true;
        _isPaused = false;
      });
      
      _startTimer();
      _listenToLocationUpdates();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error starting tracking: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _pauseTracking() {
    setState(() {
      _isPaused = !_isPaused;
    });
    
    if (_isPaused) {
      _timer?.cancel();
      _locationService.stopTracking();
    } else {
      _startTimer();
      _startTracking();
    }
  }

  void _stopTracking() {
    _timer?.cancel();
    _locationService.stopTracking();
    setState(() {
      _isTracking = false;
      _isPaused = false;
    });
    
    _showSaveDialog();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_isPaused) {
        setState(() {
          _elapsedTime = Duration(seconds: _elapsedTime.inSeconds + 1);
          _currentDistance = _locationService.calculateTotalDistance();
        });
      }
    });
  }

  void _listenToLocationUpdates() {
    _locationService.positionStream.listen((geo.Position position) {
      _updateMap(position);
    });
  }

  void _updateMap(geo.Position position) {
    // Update UI with new position (no Google Maps widget, just update state)
    if (mounted) {
      setState(() {
        _currentPosition = position;
      });
    }
  }

  void _showSaveDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Save Activity'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: const InputDecoration(
                labelText: 'Activity Title',
                border: OutlineInputBorder(),
              ),
              controller: TextEditingController(text: _title),
              onChanged: (value) => _title = value,
            ),
            const SizedBox(height: 16),
            Text('Distance: ${_currentDistance.toStringAsFixed(2)} km'),
            Text('Duration: ${_formatDuration(_elapsedTime)}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: _saveActivity,
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _saveActivity() async {
    final activity = Activity(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: _title,
      date: DateTime.now(),
      distance: _currentDistance,
      duration: _elapsedTime,
      type: widget.activityType,
      route: _locationService.route,
      startLocation: _locationService.getStartLocation(),
      endLocation: _locationService.getEndLocation(),
    );

    await _activityService.addActivity(activity);
    
    if (mounted) {
      Navigator.pop(context); // Close dialog
      Navigator.pop(context, true); // Return to home with refresh
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Activity saved successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;
    
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'Tracking ${widget.activityType.displayName}',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.blue[600],
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () {
              if (_isTracking) {
                _showStopDialog();
              } else {
                Navigator.pop(context);
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Stats Card
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue[600]!, Colors.blue[400]!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatColumn('Time', _formatDuration(_elapsedTime), Icons.timer),
                _buildStatColumn('Distance', '${_currentDistance.toStringAsFixed(2)} km', Icons.straighten),
                _buildStatColumn('Pace', _currentDistance > 0 ? '${(_elapsedTime.inMinutes / _currentDistance).toStringAsFixed(1)} min/km' : '0:00 min/km', Icons.speed),
              ],
            ),
          ),
          
          // Map
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  color: Colors.blue.shade100,
                  child: Stack(
                    children: [
                      // Simple placeholder map (no Google Maps widget - no billing required!)
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.map,
                              size: 80,
                              color: Colors.blue.shade300,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Tracking Route',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue.shade700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            if (_currentPosition != null)
                              Text(
                                'Location: ${_currentPosition!.latitude.toStringAsFixed(6)}, ${_currentPosition!.longitude.toStringAsFixed(6)}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.blue.shade600,
                                ),
                                textAlign: TextAlign.center,
                              ),
                          ],
                        ),
                      ),
                      
                      // Route visualization (simple line representation)
                      if (_isTracking && _locationService.route.isNotEmpty)
                        Positioned(
                          left: 20,
                          right: 20,
                          top: 20,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 5,
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.route, color: Colors.blue.shade600, size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  '${_locationService.route.length} points tracked',
                                  style: TextStyle(
                                    color: Colors.blue.shade700,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      
                      // Current location marker
                      if (_currentPosition != null)
                        Positioned(
                          left: MediaQuery.of(context).size.width / 2 - 30,
                          top: MediaQuery.of(context).size.height / 3,
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.3),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.location_on,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                        ),
                      
                      // Manual location detection button
                      Positioned(
                        top: 16,
                        right: 16,
                        child: FloatingActionButton(
                          mini: true,
                          onPressed: _resetMapToUserLocation,
                          backgroundColor: Colors.blue[600],
                          child: const Icon(Icons.my_location, color: Colors.white),
                          heroTag: "location_button",
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 16),
        ],
      ),
      floatingActionButton: _buildTrackingControls(),
    );
  }

  Widget _buildStatColumn(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildTrackingControls() {
    if (!_isTracking) {
      return FloatingActionButton(
        onPressed: _startTracking,
        backgroundColor: Colors.green,
        child: const Icon(Icons.play_arrow, color: Colors.white),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        FloatingActionButton(
          onPressed: _pauseTracking,
          backgroundColor: _isPaused ? Colors.orange : Colors.blue,
          child: Icon(_isPaused ? Icons.play_arrow : Icons.pause, color: Colors.white),
        ),
        FloatingActionButton(
          onPressed: _stopTracking,
          backgroundColor: Colors.red,
          child: const Icon(Icons.stop, color: Colors.white),
        ),
      ],
    );
  }

  void _resetMapToUserLocation() {
    // Re-initialize location (no map controller needed with placeholder map)
    _initializeLocation();
  }

  void _showStopDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Stop Tracking?'),
        content: const Text('Are you sure you want to stop tracking? Your progress will be saved.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _stopTracking();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Stop', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

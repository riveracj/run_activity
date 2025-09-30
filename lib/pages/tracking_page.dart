import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart' as geo;
import 'package:google_maps_flutter/google_maps_flutter.dart';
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
  
  GoogleMapController? _mapController;
  Timer? _timer;
  Duration _elapsedTime = Duration.zero;
  double _currentDistance = 0.0;
  bool _isTracking = false;
  bool _isPaused = false;
  geo.Position? _currentPosition;
  Set<Polyline> _polylines = {};
  Set<Marker> _markers = {};
  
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
    if (!mounted) return;
    
    try {
      // Get current location first
      final position = await _locationService.getCurrentLocation();
      if (position != null) {
        if (!mounted) return;
        setState(() {
          _currentPosition = position;
        });
        _updateMap(position);
      } else {
        throw Exception('Unable to get location');
      }
    } catch (e) {
      print('Error initializing location: $e');
      // Only show error snackbar when there's a problem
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
    final messenger = ScaffoldMessenger.of(context);
    try {
      await _locationService.startTracking();
      setState(() {
        _isTracking = true;
        _isPaused = false;
      });
      
      _startTimer();
      _listenToLocationUpdates();
    } catch (e) {
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(
            content: Text('Error starting tracking: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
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
    if (mounted) {
      setState(() {
        _currentPosition = position;
        
        // Update camera position
        _mapController?.animateCamera(
          CameraUpdate.newLatLng(
            LatLng(position.latitude, position.longitude),
          ),
        );
        
        // Add marker for current position
        _markers = {
          Marker(
            markerId: const MarkerId('current_location'),
            position: LatLng(position.latitude, position.longitude),
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          ),
        };
        
        // Update polyline for route
        if (_locationService.route.isNotEmpty) {
          _polylines = {
            Polyline(
              polylineId: const PolylineId('route'),
              points: _locationService.route
                  .map((p) => LatLng(p.latitude, p.longitude))
                  .toList(),
              color: Colors.blue,
              width: 5,
            ),
          };
        }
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

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    
    await _activityService.addActivity(activity);
    
    if (mounted) {
      navigator.pop(); // Close dialog
      navigator.pop(true); // Return to home with refresh
      
      messenger.showSnackBar(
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
                child: _currentPosition == null
                    ? Container(
                        color: Colors.blue.shade100,
                        child: const Center(
                          child: CircularProgressIndicator(),
                        ),
                      )
                    : GoogleMap(
                        initialCameraPosition: CameraPosition(
                          target: LatLng(
                            _currentPosition!.latitude,
                            _currentPosition!.longitude,
                          ),
                          zoom: 16,
                        ),
                        onMapCreated: (GoogleMapController controller) {
                          _mapController = controller;
                        },
                        markers: _markers,
                        polylines: _polylines,
                        myLocationEnabled: true,
                        myLocationButtonEnabled: false,
                        zoomControlsEnabled: false,
                        mapType: MapType.normal,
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
          onPressed: _resetMapToUserLocation,
          backgroundColor: Colors.blue.shade300,
          child: const Icon(Icons.my_location, color: Colors.white),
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
    if (_currentPosition != null && _mapController != null) {
      _mapController!.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
          16,
        ),
      );
    }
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

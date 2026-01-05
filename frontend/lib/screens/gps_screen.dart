// gps_screen.dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

class GpsScreen extends StatefulWidget {
  const GpsScreen({super.key});

  @override
  State<GpsScreen> createState() => _GpsScreenState();
}

class _GpsScreenState extends State<GpsScreen> {
  Position? _currentPosition;
  String _errorMessage = '';
  bool _isListening = false;
  StreamSubscription<Position>? _positionStreamSubscription;
  LocationPermission? _permissionStatus;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkPermissions();
    });
  }

  Future<void> _checkPermissions() async {
    try {
      final permission = await Geolocator.checkPermission();
      if (mounted) {
        setState(() {
          _permissionStatus = permission;
        });
      }

      if (permission == LocationPermission.denied) {
        final requestPermission = await Geolocator.requestPermission();
        if (mounted) {
          setState(() {
            _permissionStatus = requestPermission;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Permission error: ${e.toString()}';
        });
      }
    }
  }

  Future<bool> _checkLocationService() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          setState(() {
            _errorMessage =
                'Location services are disabled. Please enable them in settings.';
          });
        }
        return false;
      }
      return true;
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Error checking location service: ${e.toString()}';
        });
      }
      return false;
    }
  }

  Future<void> _getCurrentLocation() async {
    if (!await _checkLocationService()) {
      return;
    }

    final permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      await _checkPermissions();
      if (mounted && _permissionStatus == LocationPermission.denied) {
        setState(() {
          _errorMessage =
              'Location permission denied. Please grant permission in settings.';
        });
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      if (mounted) {
        setState(() {
          _errorMessage =
              'Location permission permanently denied. Please enable in settings.';
        });
        _showSettingsDialog();
      }
      return;
    }

    try {
      setState(() {
        _errorMessage = '';
      });

      final position =
          await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
            ),
          ).timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              throw TimeoutException('Location request timed out');
            },
          );

      if (mounted) {
        setState(() {
          _currentPosition = position;
        });
      }
    } on TimeoutException {
      if (mounted) {
        setState(() {
          _errorMessage = 'Location request timed out. Please try again.';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Error getting location: ${e.toString()}';
        });
      }
    }
  }

  Future<void> _startLocationUpdates() async {
    if (!await _checkLocationService()) {
      return;
    }

    final permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      await _checkPermissions();
      if (mounted &&
          _permissionStatus != LocationPermission.whileInUse &&
          _permissionStatus != LocationPermission.always) {
        setState(() {
          _errorMessage =
              'Location permission required for continuous updates.';
        });
        return;
      }
    }

    try {
      _positionStreamSubscription?.cancel();

      _positionStreamSubscription =
          Geolocator.getPositionStream(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              distanceFilter: 10, // Update every 10 meters
            ),
          ).listen(
            (Position position) {
              if (mounted) {
                setState(() {
                  _currentPosition = position;
                  _errorMessage = '';
                });
              }
            },
            onError: (error) {
              if (mounted) {
                setState(() {
                  _isListening = false;
                  _errorMessage = 'Location stream error: ${error.toString()}';
                });
              }
            },
          );

      if (mounted) {
        setState(() {
          _isListening = true;
          _errorMessage = '';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isListening = false;
          _errorMessage = 'Error starting location updates: ${e.toString()}';
        });
      }
    }
  }

  void _stopLocationUpdates() {
    _positionStreamSubscription?.cancel();
    _positionStreamSubscription = null;
    if (mounted) {
      setState(() {
        _isListening = false;
      });
    }
  }

  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Location Permission Required'),
          content: const Text(
            'Location permission is required for this feature. Please enable it in app settings.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                openAppSettings();
              },
              child: const Text('Open Settings'),
            ),
          ],
        );
      },
    );
  }

  String _getPermissionStatusText() {
    switch (_permissionStatus) {
      case LocationPermission.denied:
        return 'Denied';
      case LocationPermission.deniedForever:
        return 'Denied Forever';
      case LocationPermission.whileInUse:
        return 'While In Use';
      case LocationPermission.always:
        return 'Always';
      default:
        return 'Unknown';
    }
  }

  @override
  void dispose() {
    _positionStreamSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('GPS POC')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Permission Status: ${_getPermissionStatusText()}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (_errorMessage.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          _errorMessage,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 14,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: _getCurrentLocation,
                  child: const Text('Get Location'),
                ),
                ElevatedButton(
                  onPressed: _isListening
                      ? _stopLocationUpdates
                      : _startLocationUpdates,
                  child: Text(_isListening ? 'Stop Updates' : 'Start Updates'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_currentPosition != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Current Position:',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Latitude: ${_currentPosition!.latitude.toStringAsFixed(6)}',
                      ),
                      Text(
                        'Longitude: ${_currentPosition!.longitude.toStringAsFixed(6)}',
                      ),
                      Text(
                        'Accuracy: ${_currentPosition!.accuracy.toStringAsFixed(2)} meters',
                      ),
                      Text(
                        'Altitude: ${_currentPosition!.altitude.toStringAsFixed(2)} meters',
                      ),
                      Text(
                        'Speed: ${_currentPosition!.speed.toStringAsFixed(2)} m/s',
                      ),
                      Text(
                        'Heading: ${_currentPosition!.heading.toStringAsFixed(2)}°',
                      ),
                      Text('Timestamp: ${_currentPosition!.timestamp}'),
                    ],
                  ),
                ),
              )
            else
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Center(child: Text('No location data available')),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

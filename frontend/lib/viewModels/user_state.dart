import 'dart:async';

import 'package:flutter/material.dart';
import 'package:frontend/services/auth_service.dart';
import 'package:geolocator/geolocator.dart';
import '../models/user.dart';
import '../services/location_service.dart';

class UserState extends ChangeNotifier {
  User? _user;

  double? _lat;
  double? _lon;
  Position? _currentPosition;
  bool _isDiscoverable = false;
  StreamSubscription<Position>? _positionStreamSubscription;

  User? get user => _user;

  double? get lat => _lat;

  double? get lon => _lon;

  bool get isLoggedIn => _user != null;

  Position? get currentPosition => _currentPosition;
  bool get isSharingLocation => _isDiscoverable;

  // Set user data (e.g., after login or fetching profile)
  void setUser(User newUser) {
    _user = newUser;
    notifyListeners();
  }

  // Set current location
  void setLocation(double latitude, double longitude) {
    _lat = latitude;
    _lon = longitude;
    notifyListeners();
  }

  // Manually add points (optimistic update)
  void addPoints(int points) {
    if (_user != null) {
      _user = _user!.copyWith(totalPoints: _user!.totalPoints + points);
      notifyListeners();
    }
  }

  // Refresh user data from API
  Future<void> refreshUser() async {
    final service = AuthService();
    final userData = await service.me();

    if (!userData.containsKey('error')) {
      final user = User.fromJson(userData);
      setUser(user);
    }
  }

  void clearUser() {
    _user = null;
    _lat = null;
    _lon = null;
    final service = AuthService();
    service.logout();
    notifyListeners();
  }

  Future<void> toggleLocationSharing() async {
    if (_isDiscoverable) {
      // Stop sharing
      _positionStreamSubscription?.cancel();
      _positionStreamSubscription = null;
      _isDiscoverable = false;
      notifyListeners();
      await sendLocationToApi();
    } else {
      // Start sharing
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;

      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        final requested = await Geolocator.requestPermission();
        if (requested == LocationPermission.denied ||
            requested == LocationPermission.deniedForever) return;
      }

      _positionStreamSubscription = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 0,
        ),
      ).listen((Position position) {
        setLocation(position.latitude, position.longitude);
        notifyListeners();

        // Optionally: send to API
        // LocationService().updateLocation(...);
      });
      
      _isDiscoverable = true;
      notifyListeners();
      await sendLocationToApi();
    }
  }

  Future<void> sendLocationToApi() async {
    print('send location to api method');
    if (_lat == null || _lon == null) return;

    try {
      print('sending from userState');
      await LocationService().updateLocation(
        user!.id,
         _lat!,
        _lon!,
       _isDiscoverable,
      );
      print('Location sent to API');
    } catch (e) {
      print('Error sending location: $e');
    }
  }

  @override
  void dispose() {
    _positionStreamSubscription?.cancel();
    super.dispose();
  }
}

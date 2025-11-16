//screens/other_users_screen.dart
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:frontend/screens/challenges_screen.dart';
import 'package:frontend/screens/location_permission_screen.dart';
import '../widgets/other_users_screen_body.dart';

class OtherUsersScreen extends StatefulWidget {
  const OtherUsersScreen({super.key});

  @override
  State<OtherUsersScreen> createState() => _OtherUsersScreenState();
}

class _OtherUsersScreenState extends State<OtherUsersScreen> {
  bool _permissionChecked = false;
  bool _hasPermission = false;

  @override
  void initState() {
    super.initState();
    _checkLocationPermission();
  }

  /// Checks if the user has granted location permission
  Future<void> _checkLocationPermission() async {
    final status = await Permission.location.status;

    if (status.isGranted) {
      // Permission is already granted
      setState(() {
        _hasPermission = true;
        _permissionChecked = true;
      });
    } else {
      // Not granted, show popup
      setState(() {
        _hasPermission = false;
        _permissionChecked = true;
      });

      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showLocationPermissionPopup();
      });
    }
  }

  /// Shows the popup asking user to enable location
  void _showLocationPermissionPopup() {
    showDialog(
      context: context,
      barrierDismissible: false, // can't tap outside to dismiss
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: SizedBox(
          height: 500,
          child: LocationPermissionScreen(
            onEnable: _onPermissionGranted,
            onMaybeLater: _onMaybeLater,
          ),
        ),
      ),
    );
  }

  void _onPermissionGranted() {
    Navigator.pop(context); // close popup
    setState(() {
      _hasPermission = true;
    });
  }

  void _onMaybeLater() {
    Navigator.pop(context); // close popup
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => ChallengesScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Wait until permission check completes
    if (!_permissionChecked) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Other Users")),
      body: _hasPermission
          ? OtherUsersScreenBody() // Show users if permission granted
          : const Center(
        child: Text(
          "Location permission is required to show nearby users.",
          style: TextStyle(fontSize: 16, color: Colors.black54),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

//widgets/location_permission_screen_body.dart
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:permission_handler/permission_handler.dart';

class LocationPermissionScreenBody extends StatefulWidget {
  final VoidCallback onEnable;
  final VoidCallback onMaybeLater;

  const LocationPermissionScreenBody({
    super.key,
    required this.onEnable,
    required this.onMaybeLater,
  });

  @override
  State<LocationPermissionScreenBody> createState() =>
      _LocationPermissionScreenBodyState();
}

class _LocationPermissionScreenBodyState
    extends State<LocationPermissionScreenBody> {
  String _errorMessage = '';
  bool _isRequesting = false;
  bool _permanentlyDenied = false;

  Future<void> _requestLocationPermission() async {
    setState(() {
      _isRequesting = true;
      _errorMessage = '';
      _permanentlyDenied = false;
    });

    final status = await Permission.location.request();

    setState(() {
      _isRequesting = false;
    });

    if (status.isGranted) {
      widget.onEnable();
    } else if (status.isDenied) {
      setState(() {
        _errorMessage = "You denied the permission.";
      });
    } else if (status.isPermanentlyDenied) {
      setState(() {
        _permanentlyDenied = true;
        _errorMessage =
        "Location permission permanently denied. Please enable it in settings.";
      });
    }
  }

  void _openAppSettings() async {
    await openAppSettings();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SvgPicture.asset(
              'assets/icons/location.svg',
              height: 160,
              width: 160,
            ),
            const SizedBox(height: 24),
            const Text(
              "Enable Location",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            const Text(
              "We use your location to help you discover and connect "
                  "with other nearby users, and to improve your experience in the app.",
              style: TextStyle(
                  fontSize: 16, color: Colors.black54, height: 1.4),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            if (_errorMessage.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Text(
                  _errorMessage,
                  style: const TextStyle(color: Colors.red, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
              ),
            if (_isRequesting)
              const Padding(
                padding: EdgeInsets.all(8.0),
                child: CircularProgressIndicator(),
              ),
            if (!_permanentlyDenied)
              FloatingActionButton.extended(
                backgroundColor: const Color(0xFF273469),
                foregroundColor: const Color(0xFFE4D9FF),
                onPressed: _requestLocationPermission,
                label: const Text(
                  "Enable",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            if (_permanentlyDenied)
              FloatingActionButton.extended(
                backgroundColor: const Color(0xFF273469),
                foregroundColor: const Color(0xFFE4D9FF),
                onPressed: _openAppSettings,
                label: const Text(
                  "Open Settings",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: widget.onMaybeLater,
              child: const Text(
                "Maybe later",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

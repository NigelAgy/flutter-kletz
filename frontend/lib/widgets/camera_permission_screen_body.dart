//widgets/camera_permission_screen_body.dart
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:permission_handler/permission_handler.dart';

class CameraPermissionScreenBody extends StatefulWidget {
  final VoidCallback onEnable;
  final VoidCallback onMaybeLater;

  const CameraPermissionScreenBody({
    super.key,
    required this.onEnable,
    required this.onMaybeLater,
  });

  @override
  State<CameraPermissionScreenBody> createState() =>
      _CameraPermissionScreenBodyState();
}

class _CameraPermissionScreenBodyState
    extends State<CameraPermissionScreenBody> {

  String _errorMessage = '';
  bool _isRequesting = false;
  bool _permanentlyDenied = false;

  Future<void> _requestCameraPermission() async {
    setState(() {
      _isRequesting = true;
      _errorMessage = '';
      _permanentlyDenied = false;
    });

    final status = await Permission.camera.request();

    setState(() => _isRequesting = false);

    if (status.isGranted) {
      widget.onEnable();
    } else if (status.isDenied) {
      setState(() {
        _errorMessage = "You denied the camera permission.";
      });
    } else if (status.isPermanentlyDenied) {
      setState(() {
        _errorMessage =
        "Camera permission is permanently denied. Please enable it in Settings.";
        _permanentlyDenied = true;
      });
    }
  }

  Future<void> _openAppSettings() async {
    await openAppSettings();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(
            "assets/icons/camera.svg",
            height: 160,
            width: 160,
          ),
          const SizedBox(height: 24),

          const Text(
            "Enable Camera",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 12),
          const Text(
            "We need access to your camera to allow you to take pictures, "
                "scan QR codes, and use camera-based features in the app.",
            style: TextStyle(fontSize: 16, color: Colors.black54, height: 1.4),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 24),

          if (_errorMessage.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                _errorMessage,
                style: const TextStyle(color: Colors.red, fontSize: 14),
                textAlign: TextAlign.center,
              ),
            ),

          if (_isRequesting)
            const CircularProgressIndicator(),

          if (!_permanentlyDenied && !_isRequesting)
            FloatingActionButton.extended(
              backgroundColor: const Color(0xFF273469),
              foregroundColor: const Color(0xFFE4D9FF),
              onPressed: _requestCameraPermission,
              label: const Text(
                "Allow",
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
    );
  }
}

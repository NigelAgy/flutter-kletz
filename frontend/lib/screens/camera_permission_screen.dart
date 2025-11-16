//screens/camera_location_screen.dart
import 'package:flutter/material.dart';
import '../widgets/camera_permission_screen_body.dart';

class CameraPermissionScreen extends StatelessWidget {
  final VoidCallback onEnable;
  final VoidCallback onMaybeLater;

  const CameraPermissionScreen({
    super.key,
    required this.onEnable,
    required this.onMaybeLater,
  });

  @override
  Widget build(BuildContext context) {
    return CameraPermissionScreenBody(
      onEnable: onEnable,
      onMaybeLater: onMaybeLater,
    );
  }
}

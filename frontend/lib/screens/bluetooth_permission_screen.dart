import 'package:flutter/material.dart';
import '../widgets/bluetooth_permission_screen_body.dart';

class BluetoothPermissionScreen extends StatelessWidget {
  final VoidCallback onEnable;
  final VoidCallback onMaybeLater;

  const BluetoothPermissionScreen({
    super.key,
    required this.onEnable,
    required this.onMaybeLater,
  });

  @override
  Widget build(BuildContext context) {
    return BluetoothPermissionScreenBody(
      onEnable: onEnable,
      onMaybeLater: onMaybeLater,
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:permission_handler/permission_handler.dart';

class BluetoothPermissionScreenBody extends StatefulWidget {
  final VoidCallback onEnable;
  final VoidCallback onMaybeLater;

  const BluetoothPermissionScreenBody({
    super.key,
    required this.onEnable,
    required this.onMaybeLater,
  });

  @override
  State<BluetoothPermissionScreenBody> createState() =>
      _BluetoothPermissionScreenBodyState();
}

class _BluetoothPermissionScreenBodyState
    extends State<BluetoothPermissionScreenBody> {
  bool _isRequesting = false;
  bool _permanentlyDenied = false;
  String _errorMessage = '';

  Future<void> _requestBluetoothPermission() async {
    setState(() {
      _isRequesting = true;
      _errorMessage = '';
      _permanentlyDenied = false;
    });

    final status = await Permission.bluetoothScan.request();


    setState(() => _isRequesting = false);

    if (status.isGranted) {
      widget.onEnable();
    } else if (status.isDenied) {
      setState(() {
        _errorMessage = "You denied Bluetooth permission.";
      });
    } else if (status.isPermanentlyDenied) {
      setState(() {
        _permanentlyDenied = true;
        _errorMessage =
        "Bluetooth permission permanently denied. Please enable it in Settings.";
      });
    }
  }

  Future<void> _openSettings() async {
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
            "assets/icons/bluetooth.svg",
            height: 160,
            width: 160,
          ),

          const SizedBox(height: 24),
          const Text(
            "Enable Bluetooth",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 12),
          const Text(
            "We need Bluetooth access to detect nearby devices and enable wireless features.",
            style: TextStyle(fontSize: 16, color: Colors.black54),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 24),

          if (_errorMessage.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                _errorMessage,
                style: const TextStyle(color: Colors.red),
                textAlign: TextAlign.center,
              ),
            ),

          if (_isRequesting)
            const CircularProgressIndicator(),

          if (!_isRequesting && !_permanentlyDenied)
            FloatingActionButton.extended(
              backgroundColor: const Color(0xFF273469),
              foregroundColor: const Color(0xFFE4D9FF),
              onPressed: _requestBluetoothPermission,
              label: const Text("Allow"),
            ),

          if (_permanentlyDenied)
            FloatingActionButton.extended(
              backgroundColor: const Color(0xFF273469),
              foregroundColor: const Color(0xFFE4D9FF),
              onPressed: _openSettings,
              label: const Text("Open Settings"),
            ),

          const SizedBox(height: 20),
          GestureDetector(
            onTap: widget.onMaybeLater,
            child: const Text(
              "Maybe later",
              style: TextStyle(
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

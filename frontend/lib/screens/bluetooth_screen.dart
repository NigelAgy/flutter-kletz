// bluetooth_screen.dart
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_ble_peripheral/flutter_ble_peripheral.dart';

class BluetoothScreen extends StatefulWidget {
  const BluetoothScreen({super.key});

  @override
  State<BluetoothScreen> createState() => _BluetoothScreenState();
}

class _BluetoothScreenState extends State<BluetoothScreen> {
  String localName = 'Unknown Device';
  bool bluetoothOn = false;
  bool isScanning = false;
  bool isAdvertising = false;

  List<ScanResult> scanResults = [];

  final advertiser = FlutterBlePeripheral();

  @override
  void initState() {
    super.initState();
    _getLocalName();
    _listenBluetoothState();
  }

  // Get local device name (Android/iOS)
  Future<void> _getLocalName() async {
    try {
      DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
      String? name;
      if (Theme.of(context).platform == TargetPlatform.android) {
        var androidInfo = await deviceInfo.androidInfo;
        name = androidInfo.model;
      } else {
        var iosInfo = await deviceInfo.iosInfo;
        name = iosInfo.name;
      }
      setState(() {
        localName = name ?? 'Unknown Device';
      });
    } catch (e) {
      setState(() {
        localName = 'Error getting name';
      });
    }
  }

  // Monitor Bluetooth state
  void _listenBluetoothState() {
    FlutterBluePlus.state.listen((state) {
      setState(() {
        bluetoothOn = state == BluetoothState.on;
      });

      if (!bluetoothOn) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bluetooth is OFF. Please enable it.')),
        );
      }
    });
  }

  // Start BLE advertising
  Future<void> _startAdvertising() async {
    final advertiseData = AdvertiseData(
      includeDeviceName: true,
      manufacturerId: 1234,
      manufacturerData: Uint8List.fromList([1,2,3,4])
    );

    await advertiser.start(advertiseData: advertiseData);
    setState(() {
      isAdvertising = true;
    });
  }

  // Stop BLE advertising
  Future<void> _stopAdvertising() async {
    await advertiser.stop();
    setState(() {
      isAdvertising = false;
    });
  }

  // Start scanning for nearby devices
  void _startScan() {
    scanResults.clear();
    setState(() {
      isScanning = true;
    });

    FlutterBluePlus.startScan(timeout: const Duration(seconds: 5));

    FlutterBluePlus.scanResults.listen((results) {
      setState(() {
        scanResults = results;
      });
    });
  }

  // Stop scanning
  void _stopScan() async {
    await FlutterBluePlus.stopScan();
    setState(() {
      isScanning = false;
    });
  }

  @override
  void dispose() {
    _stopAdvertising();
    _stopScan();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bluetooth POC')),
      body: Column(
        children: [
          const SizedBox(height: 10),
          Text('Local device name: $localName', style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 10),

          // Advertising controls
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: isAdvertising ? null : _startAdvertising,
                child: const Text('Start Advertising'),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: isAdvertising ? _stopAdvertising : null,
                child: const Text('Stop Advertising'),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Scanning controls
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: isScanning ? null : _startScan,
                child: const Text('Start Scan'),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: isScanning ? _stopScan : null,
                child: const Text('Stop Scan'),
              ),
            ],
          ),

          const Divider(),
          Expanded(
            child: scanResults.isEmpty
                ? const Center(child: Text('No devices found'))
                : ListView.builder(
              itemCount: scanResults.length,
              itemBuilder: (context, index) {
                final device = scanResults[index].device;
                final rssi = scanResults[index].rssi;
                return ListTile(
                  title: Text(device.name.isEmpty ? 'Unknown device' : device.name),
                  subtitle: Text(device.id.id),
                  trailing: Text('RSSI: $rssi'),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// bluetooth_screen.dart
import 'dart:async';
import 'dart:io' show Platform;
import 'dart:typed_data';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_ble_peripheral/flutter_ble_peripheral.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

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
  String errorMessage = '';

  List<ScanResult> scanResults = [];

  final advertiser = FlutterBlePeripheral();
  StreamSubscription<BluetoothAdapterState>? _bluetoothStateSubscription;
  StreamSubscription<List<ScanResult>>? _scanResultsSubscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeBluetooth();
    });
  }

  Future<void> _initializeBluetooth() async {
    try {
      await _getLocalName();
      await _checkBluetoothState();
      _listenBluetoothState();
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = 'Error initializing: ${e.toString()}';
        });
      }
    }
  }

  // Get local device name (Android/iOS)
  Future<void> _getLocalName() async {
    try {
      DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
      String? name;
      if (Platform.isAndroid) {
        var androidInfo = await deviceInfo.androidInfo;
        name = androidInfo.model;
      } else if (Platform.isIOS) {
        var iosInfo = await deviceInfo.iosInfo;
        name = iosInfo.name;
      } else {
        name = 'Unknown Platform';
      }
      if (mounted) {
        setState(() {
          localName = name ?? 'Unknown Device';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          localName = 'Error getting name: ${e.toString()}';
        });
      }
    }
  }

  // Check initial Bluetooth state
  Future<void> _checkBluetoothState() async {
    try {
      final state = await FlutterBluePlus.adapterState.first;
      if (mounted) {
        setState(() {
          bluetoothOn = state == BluetoothAdapterState.on;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = 'Error checking Bluetooth state: ${e.toString()}';
        });
      }
    }
  }

  // Monitor Bluetooth state
  void _listenBluetoothState() {
    _bluetoothStateSubscription?.cancel();
    _bluetoothStateSubscription = FlutterBluePlus.adapterState.listen(
      (state) {
        if (!mounted) return;

        setState(() {
          bluetoothOn = state == BluetoothAdapterState.on;
        });

        if (!bluetoothOn && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Bluetooth is OFF. Please enable it.'),
            ),
          );
        }
      },
      onError: (error) {
        if (mounted) {
          setState(() {
            errorMessage = 'Bluetooth state error: ${error.toString()}';
          });
        }
      },
    );
  }

  // Start BLE advertising
  Future<void> _startAdvertising() async {
    if (!bluetoothOn) {
      _showError('Please enable Bluetooth first');
      return;
    }

    try {
      final advertiseData = AdvertiseData(
        includeDeviceName: true,
        manufacturerId: 1234,
        manufacturerData: Uint8List.fromList([1, 2, 3, 4]),
      );

      await advertiser.start(advertiseData: advertiseData);
      if (mounted) {
        setState(() {
          isAdvertising = true;
          errorMessage = '';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isAdvertising = false;
          errorMessage = 'Advertising error: ${e.toString()}';
        });
        _showError('Failed to start advertising: ${e.toString()}');
      }
    }
  }

  // Stop BLE advertising
  Future<void> _stopAdvertising() async {
    try {
      await advertiser.stop();
      if (mounted) {
        setState(() {
          isAdvertising = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = 'Stop advertising error: ${e.toString()}';
        });
      }
    }
  }

  // Start scanning for nearby devices
  Future<void> _startScan() async {
    if (!bluetoothOn) {
      _showError('Please enable Bluetooth first');
      return;
    }

    try {
      scanResults.clear();
      if (mounted) {
        setState(() {
          isScanning = true;
          errorMessage = '';
        });
      }

      await FlutterBluePlus.startScan(timeout: const Duration(seconds: 5));

      _scanResultsSubscription?.cancel();
      _scanResultsSubscription = FlutterBluePlus.scanResults.listen(
        (results) {
          if (mounted) {
            setState(() {
              scanResults = _sortScanResults(results);
            });
          }
        },
        onError: (error) {
          if (mounted) {
            setState(() {
              isScanning = false;
              errorMessage = 'Scan error: ${error.toString()}';
            });
          }
        },
      );

      // Auto-stop after timeout
      Future.delayed(const Duration(seconds: 5), () {
        if (mounted && isScanning) {
          _stopScan();
        }
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          isScanning = false;
          errorMessage = 'Start scan error: ${e.toString()}';
        });
        _showError('Failed to start scan: ${e.toString()}');
      }
    }
  }

  // Stop scanning
  Future<void> _stopScan() async {
    try {
      _scanResultsSubscription?.cancel();
      _scanResultsSubscription = null;
      await FlutterBluePlus.stopScan();
      if (mounted) {
        setState(() {
          isScanning = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isScanning = false;
          errorMessage = 'Stop scan error: ${e.toString()}';
        });
      }
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    }
  }

  // Get signal strength information from RSSI
  ({String label, Color color}) _getSignalStrength(int rssi) {
    if (rssi >= -50) {
      return (label: 'Excellent', color: Colors.green);
    } else if (rssi >= -60) {
      return (label: 'Good', color: Colors.lightGreen);
    } else if (rssi >= -70) {
      return (label: 'Fair', color: Colors.orange);
    } else if (rssi >= -90) {
      return (label: 'Weak', color: Colors.deepOrange);
    } else {
      return (label: 'Very Weak', color: Colors.red);
    }
  }

  // Sort scan results: first by name availability, then by signal strength (RSSI)
  List<ScanResult> _sortScanResults(List<ScanResult> results) {
    return List.from(results)..sort((a, b) {
      // First sort by name availability
      final aHasName = _hasDeviceName(a.device, a.advertisementData);
      final bHasName = _hasDeviceName(b.device, b.advertisementData);

      if (aHasName != bHasName) {
        // Devices with names come first (true > false)
        return bHasName ? 1 : -1;
      }

      // If both have names or both don't have names, sort by RSSI (higher = stronger)
      // Higher RSSI (less negative) = stronger signal, so we want descending order
      return b.rssi.compareTo(a.rssi);
    });
  }

  // Check if device has a real name (not a fallback identifier)
  bool _hasDeviceName(
    BluetoothDevice device,
    AdvertisementData advertisementData,
  ) {
    // Check if device has a real name
    if (device.name.isNotEmpty) {
      return true;
    }

    // Check if advertisement has a local name
    if (advertisementData.localName.isNotEmpty) {
      return true;
    }

    // Check if advertisement has an adv name
    if (advertisementData.advName.isNotEmpty) {
      return true;
    }

    // Otherwise it's a fallback identifier
    return false;
  }

  // Get device name from multiple sources (device name, advertisement data, or fallback)
  String _getDeviceName(
    BluetoothDevice device,
    AdvertisementData advertisementData,
  ) {
    // First try device name
    if (device.name.isNotEmpty) {
      return device.name;
    }

    // Then try advertisement local name
    if (advertisementData.localName.isNotEmpty) {
      return advertisementData.localName;
    }

    // Try to extract name from advertisement data
    if (advertisementData.advName.isNotEmpty) {
      return advertisementData.advName;
    }

    // Fallback: use last 6 characters of device ID as identifier
    final deviceId = device.id.id;
    if (deviceId.length >= 6) {
      return 'Device ${deviceId.substring(deviceId.length - 6).toUpperCase()}';
    }

    return 'Unknown Device (${deviceId.substring(0, deviceId.length > 8 ? 8 : deviceId.length)})';
  }

  // Build visual signal bars based on RSSI
  List<Widget> _buildSignalBars(int rssi) {
    int bars;
    Color barColor;

    if (rssi >= -50) {
      bars = 4;
      barColor = Colors.green;
    } else if (rssi >= -60) {
      bars = 3;
      barColor = Colors.lightGreen;
    } else if (rssi >= -70) {
      bars = 2;
      barColor = Colors.orange;
    } else if (rssi >= -90) {
      bars = 1;
      barColor = Colors.deepOrange;
    } else {
      bars = 0;
      barColor = Colors.red;
    }

    return List.generate(4, (index) {
      return Container(
        width: 4,
        height: (index + 1) * 4.0,
        margin: const EdgeInsets.symmetric(horizontal: 1),
        decoration: BoxDecoration(
          color: index < bars ? barColor : Colors.grey[300],
          borderRadius: BorderRadius.circular(2),
        ),
      );
    });
  }

  @override
  void dispose() {
    _bluetoothStateSubscription?.cancel();
    _scanResultsSubscription?.cancel();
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
          Text(
            'Local device name: $localName',
            style: const TextStyle(fontSize: 20),
          ),
          Text(
            'Bluetooth: ${bluetoothOn ? "ON" : "OFF"}',
            style: TextStyle(
              color: bluetoothOn ? Colors.green : Colors.red,
              fontSize: 16,
            ),
          ),
          if (errorMessage.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                errorMessage,
                style: const TextStyle(color: Colors.red, fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ),
          const SizedBox(height: 10),

          // Advertising controls
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: (isAdvertising || !bluetoothOn)
                    ? null
                    : _startAdvertising,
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
                onPressed: (isScanning || !bluetoothOn) ? null : _startScan,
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
                      final scanResult = scanResults[index];
                      final device = scanResult.device;
                      final rssi = scanResult.rssi;
                      final advertisementData = scanResult.advertisementData;
                      final signalStrength = _getSignalStrength(rssi);

                      // Try to get device name from multiple sources
                      String deviceName = _getDeviceName(
                        device,
                        advertisementData,
                      );

                      return ListTile(
                        title: Text(
                          deviceName,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          'ID: ${device.id.id}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: _buildSignalBars(rssi),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${rssi} dBm',
                              style: TextStyle(
                                fontSize: 12,
                                color: signalStrength.color,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              signalStrength.label,
                              style: TextStyle(
                                fontSize: 10,
                                color: signalStrength.color,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

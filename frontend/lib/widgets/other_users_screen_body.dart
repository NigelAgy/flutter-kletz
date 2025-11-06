import 'package:flutter/material.dart';
import '../screens/bluetooth_screen.dart';
import '../screens/gps_screen.dart';

class OtherUsersScreenBody extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("This should be the other users screen."),
        Text("Elvira"),
        Text("Samy"),
        Text("Luis"),
        Text("Nigel"),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const BluetoothScreen(),
                  ),
                );
              },
              child: const Text('Bluetooth Screen'),
            ),
            const SizedBox(width: 10),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const GpsScreen()),
                );
              },
              child: const Text('GPS Screen'),
            ),
          ],
        ),
      ],
    );
  }
}

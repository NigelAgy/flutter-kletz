import 'package:flutter/material.dart';
import 'package:frontend/widgets/map_screen.dart';
import 'package:frontend/widgets/nearby_user_row.dart';
import 'gps_screen.dart';

class OtherUsersScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Column(
              children: [
                Text("This should be the other users screen."),
                NearbyUserRow(),
                NearbyUserRow(),
                NearbyUserRow(),
                NearbyUserRow(),

                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const GpsScreen(),
                      ),
                    );
                  },
                  child: const Text('GPS Screen'),
                ),
              ],
            ),
          ),
          Expanded(flex: 6, child: MapScreen()),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:frontend/widgets/map_screen.dart';
import 'package:provider/provider.dart';
import '../viewModels/user_state.dart';
import 'gps_screen.dart';

class OtherUsersScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final userState = context.watch<UserState>();
    final position = userState.currentPosition;
    final isSharing = userState.isSharingLocation;

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Column(
              children: [
                Text("This should be the other users screen."),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: ElevatedButton(
                    onPressed: () => userState.toggleLocationSharing(),
                    child: Text(
                      isSharing ? 'Stop Sharing Location' : 'Share Location',
                    ),
                  ),
                ),
                if (position != null)
                  Text(
                    'Current Position: ${position.latitude.toStringAsFixed(6)}, '
                    '${position.longitude.toStringAsFixed(6)}',
                  ),
                ElevatedButton(
                  onPressed: () {
                    userState.sendLocationToApi();
                  },
                  child: const Text('Send location to api'),
                ),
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

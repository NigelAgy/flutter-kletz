import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class MapUser {
  final String id;
  final String name;
  final LatLng position;

  MapUser({required this.id, required this.name, required this.position});
}

class MapScreen extends StatelessWidget {
  final LatLng currentUserPosition;
  final List<MapUser> otherUsers;
  final Function(MapUser) onUserTap;

  const MapScreen({
    super.key,
    required this.currentUserPosition,
    required this.otherUsers,
    required this.onUserTap,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        FlutterMap(
          options: MapOptions(
            initialCenter: currentUserPosition,
            initialZoom: 18,
          ),
          children: [
            TileLayer(
              urlTemplate:
                  "https://a.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png",
              userAgentPackageName: 'Kletz/0.1 (personal project)',
            ),
            MarkerLayer(
              markers: [
                // Current User
                Marker(
                  point: currentUserPosition,
                  width: 40,
                  height: 40,
                  child: const Icon(
                    Icons.my_location,
                    color: Colors.blue,
                    size: 30,
                  ),
                ),
                // Other Users
                ...otherUsers.map((user) => Marker(
                      point: user.position,
                      width: 50,
                      height: 50,
                      child: GestureDetector(
                        onTap: () => onUserTap(user),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.green, width: 2),
                              ),
                              child: const Icon(Icons.person, color: Colors.grey),
                            ),
                            // Small name label
                            Container(
                              color: Colors.white.withValues(alpha: 0.8),
                              child: Text(
                                user.name,
                                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )),
              ],
            ),
          ],
        ),
        
         // Attribution overlay
        Positioned(
          bottom: 8,
          right: 8,
          child: Container(
            color: Colors.white.withValues(alpha: 0.7),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: const Text(
              '© OpenStreetMap contributors',
              style: TextStyle(fontSize: 10),
            ),
          ),
        ),
      ],
    );
  }
}

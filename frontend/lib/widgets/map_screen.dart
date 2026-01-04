import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  final double latitude = 52.3237;
  final double longitude = 4.9682;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        FlutterMap(
          options: MapOptions(
            initialCenter: LatLng(latitude, longitude),
            initialZoom: 19,
          ),
          children: [
            TileLayer(
              urlTemplate:
                  "https://a.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png",
              userAgentPackageName: 'Kletz/0.1 (personal project)',
              errorTileCallback:
                  (TileImage tile, Object error, StackTrace? stackTrace) {
                    print("Tile failed: $tile → $error");
                    if (stackTrace != null) print(stackTrace);
                  },
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: LatLng(latitude, longitude),
                  width: 40,
                  height: 40,
                  child: const Icon(
                    Icons.location_on,
                    color: Colors.red,
                    size: 40,
                  ),
                ),
              ],
            ),
          ],
        ),

        // Attribution overlay
        Positioned(
          bottom: 8,
          right: 8,
          child: Container(
            color: Colors.white.withOpacity(0.7),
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

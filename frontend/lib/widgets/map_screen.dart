import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class MapUser {
  final String id;
  final String name;
  final LatLng position;
  final String? photoUrl;
  final DateTime? lastSeen;

  MapUser({
    required this.id,
    required this.name,
    required this.position,
    this.photoUrl,
    this.lastSeen,
  });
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

  Widget _buildUserAvatar(String? photoUrl, String name, double radius) {
    if (photoUrl != null && photoUrl.isNotEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: Colors.white,
        child: ClipOval(
          child: Image.network(
            photoUrl,
            width: radius * 2,
            height: radius * 2,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return _buildFallbackAvatar(name, radius);
            },
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return _buildFallbackAvatar(name, radius);
            },
          ),
        ),
      );
    }
    return _buildFallbackAvatar(name, radius);
  }

  Widget _buildFallbackAvatar(String name, double radius) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: Colors.white,
      child: Text(
        name.isNotEmpty ? name[0].toUpperCase() : '?',
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Color(0xFF2F793A),
        ),
      ),
    );
  }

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
                  width: 60,
                  height: 60,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Outer pulse ring
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.blue.withValues(alpha: 0.15),
                        ),
                      ),
                      // Middle ring
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.blue.withValues(alpha: 0.25),
                        ),
                      ),
                      // Inner filled circle
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.blue.shade400,
                              Colors.blue.shade600,
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.blue.withValues(alpha: 0.4),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.person,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ],
                  ),
                ),
                // Other Users
                ...otherUsers.map((user) => Marker(
                      point: user.position,
                      width: 70,
                      height: 80,
                      child: GestureDetector(
                        onTap: () => onUserTap(user),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Avatar with gradient border
                            Container(
                              padding: const EdgeInsets.all(2.5),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Color(0xFF2F793A),
                                    Color(0xFF4CAF50),
                                  ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF2F793A).withValues(alpha: 0.4),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: _buildUserAvatar(user.photoUrl, user.name, 18),
                            ),
                            const SizedBox(height: 4),
                            // Name label with pill design
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.15),
                                    blurRadius: 4,
                                    offset: const Offset(0, 1),
                                  ),
                                ],
                              ),
                              child: Text(
                                user.name.length > 8 
                                    ? '${user.name.substring(0, 8)}...' 
                                    : user.name,
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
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

//screens/location_permission_screen.dart
import 'package:flutter/material.dart';
import '../widgets/location_permission_screen_body.dart';


//class LocationPermissionScreen extends StatelessWidget {
//  @override
//  Widget build(BuildContext context) {
//    return Scaffold(
 //       body: LocationPermissionScreenBody()
 //   );
//  }
//}

class LocationPermissionScreen extends StatelessWidget {
  final VoidCallback onEnable;
  final VoidCallback onMaybeLater;

  const LocationPermissionScreen({
    super.key,
    required this.onEnable,
    required this.onMaybeLater,
  });

  @override
  Widget build(BuildContext context) {
    return LocationPermissionScreenBody(
      onEnable: onEnable,
      onMaybeLater: onMaybeLater,
    );
  }
}
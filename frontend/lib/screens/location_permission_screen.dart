import 'package:flutter/material.dart';
import '../widgets/location_permission_screen_body.dart';

class LocationPermissionScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: LocationPermissionScreenBody()
    );
  }
}
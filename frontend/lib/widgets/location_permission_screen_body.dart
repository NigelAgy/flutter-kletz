import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class LocationPermissionScreenBody extends StatefulWidget {
  const LocationPermissionScreenBody({super.key});

  @override
  State<LocationPermissionScreenBody> createState() =>
      _LocationPermissionScreenBodyState();
}

class _LocationPermissionScreenBodyState
    extends State<LocationPermissionScreenBody> {
  @override
  Widget build(BuildContext context) {
    return Center( // centers the column horizontally and vertically
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center, // vertical
          crossAxisAlignment: CrossAxisAlignment.center, // horizontal
          mainAxisSize: MainAxisSize.min, // prevents full height stretching
          children: [
            SvgPicture.asset(
              'assets/icons/location.svg',
              height: 120,
              width: 120,
            ),
            const SizedBox(height: 20),
            const Text(
              "Hello world location",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

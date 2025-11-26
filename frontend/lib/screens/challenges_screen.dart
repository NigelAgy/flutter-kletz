import 'package:flutter/material.dart';
import 'package:frontend/widgets/daily_challenge_card.dart';
import 'package:frontend/widgets/daily_challenge_container.dart';
import 'package:frontend/widgets/personal_challenge_container.dart';
import 'package:frontend/widgets/points_streak_header.dart';   // ← ADD THIS IMPORT
import 'package:frontend/screens/camera_permission_screen.dart';
import 'package:frontend/screens/bluetooth_permission_screen.dart';

class ChallengesScreen extends StatefulWidget {
  @override
  _ChallengesScreenState createState() => _ChallengesScreenState();
}

class _ChallengesScreenState extends State<ChallengesScreen> {

  void _showCameraPermissionPopup() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: SizedBox(
          height: 500,
          child: CameraPermissionScreen(
            onEnable: () {
              Navigator.pop(context);
              print("Camera permission granted!");
            },
            onMaybeLater: () {
              Navigator.pop(context);
            },
          ),
        ),
      ),
    );
  }

  void _showBluetoothPermissionPopup() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: SizedBox(
          height: 500,
          child: BluetoothPermissionScreen(
            onEnable: () {
              Navigator.pop(context);
              print("Bluetooth permission granted!");
            },
            onMaybeLater: () {
              Navigator.pop(context);
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [

              /// ⭐ NEW: Reusable Points + Streak Header
              const PointsStreakHeader(points: 240, streak: 6),

              const SizedBox(height: 30),

              Center(
                child: Column(
                  children: [
                    ElevatedButton(
                      onPressed: _showCameraPermissionPopup,
                      child: const Text("Test Camera Permission"),
                    ),

                    const SizedBox(height: 12),

                    ElevatedButton(
                      onPressed: _showBluetoothPermissionPopup,
                      child: const Text("Test Bluetooth Permission"),
                    ),

                    const SizedBox(height: 40),

                    DailyChallengeContainer(),
                    const SizedBox(height: 40),
                    PersonalChallengeContainer(),

                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

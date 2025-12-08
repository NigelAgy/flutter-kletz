import 'package:flutter/material.dart';
//import 'package:frontend/widgets/daily_challenge_card.dart';
import 'package:frontend/widgets/daily_challenge_container.dart';
import 'package:frontend/widgets/personal_challenge_container.dart';
import 'package:frontend/widgets/points_streak_header.dart';   // ← ADD THIS IMPORT
import 'package:frontend/screens/camera_permission_screen.dart';
import 'package:frontend/screens/bluetooth_permission_screen.dart';
import '../viewModels/extra_challenge_models.dart';
import '../widgets/extra_challenges_section.dart';


class ChallengesScreen extends StatefulWidget {
  @override
  _ChallengesScreenState createState() => _ChallengesScreenState();
}

class _ChallengesScreenState extends State<ChallengesScreen> {
  final List<ExtraChallengeCategory> mockCategories = [
    ExtraChallengeCategory(
      title: "Icebreakers",
      items: [
        ExtraChallengeItemModel(id: "ice1", index: 1),
        ExtraChallengeItemModel(id: "ice2", index: 2, isCompleted: true),
        ExtraChallengeItemModel(id: "ice3", index: 3),
        ExtraChallengeItemModel(id: "ice4", index: 4),
      ],
    ),
    ExtraChallengeCategory(
      title: "Observation Starters",
      items: [
        ExtraChallengeItemModel(id: "obs1", index: 1),
        ExtraChallengeItemModel(id: "obs2", index: 2),
        ExtraChallengeItemModel(id: "obs3", index: 3, isCompleted: true),
        ExtraChallengeItemModel(id: "obs4", index: 4),
      ],
    ),
    ExtraChallengeCategory(
      title: "Compliments & Positivity",
      items: [
        ExtraChallengeItemModel(id: "pos1", index: 1, isCompleted: true),
        ExtraChallengeItemModel(id: "pos2", index: 2),
        ExtraChallengeItemModel(id: "pos3", index: 3),
        ExtraChallengeItemModel(id: "pos4", index: 4),
      ],
    ),
  ];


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

                    ExtraChallengesSection(
                      categories: mockCategories,
                      onClickOpen: (id) {
                        print("Opening challenge: $id");
                      },
                    ),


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

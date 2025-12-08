import 'package:flutter/material.dart';
import 'package:frontend/screens/challenges_screen.dart';
import 'package:frontend/screens/enter_email_screen.dart';
import 'package:frontend/screens/main_navigation_screen.dart';
import 'package:frontend/widgets/animated_boxes_screen.dart';
import 'package:frontend/services/token_storage.dart';

class StartUpScreen extends StatefulWidget {
  const StartUpScreen({super.key});

  @override
  State<StatefulWidget> createState() => _StartUpScreenState();
}

class _StartUpScreenState extends State<StartUpScreen> {
  @override
  void initState() {
    super.initState();
    _checkTokenAndNavigate();
  }

  Future<void> _checkTokenAndNavigate() async {
    try {
      // Get stored token (null if user not logged in)
      final storedToken = await TokenStorage.getAccessToken();

      // Wait a tiny bit for animation to show (optional)
      await Future.delayed(const Duration(seconds: 1));

      if (!mounted) return;

      if (storedToken != null && storedToken.isNotEmpty) {
        // Token exists → navigate to main app
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => MainNavigationScreen()),
        );
      } else {
        // No token → navigate to email/login
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => EmailEntryScreen()),
        );
      }
    } catch (e) {
      // In case of error, fallback to login
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => EmailEntryScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Container(
          color: const Color(0xFFE4D9FF),
          child: const Center(
            child: AnimatedBoxes(), // your animated splash
          ),
        ),
      ),
    );
  }
}

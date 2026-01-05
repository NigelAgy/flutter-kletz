import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:frontend/screens/enter_email_screen.dart';
import 'package:frontend/screens/main_navigation_screen.dart';
import 'package:frontend/widgets/animated_boxes_screen.dart';
import 'package:frontend/services/token_storage.dart';
import 'package:frontend/services/auth_service.dart';
import 'package:frontend/viewModels/user_state.dart';
import 'package:frontend/models/user.dart';

class StartUpScreen extends StatefulWidget {
  const StartUpScreen({super.key});

  @override
  State<StatefulWidget> createState() => _StartUpScreenState();
}

class _StartUpScreenState extends State<StartUpScreen> {
  String? _errorMessage;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    print("🚀 StartUpScreen initialized");
    _checkTokenAndNavigate();
  }

  Future<void> _checkTokenAndNavigate() async {
    print("🔍 Sending token check...");
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Get stored token (null if user not logged in)
      final storedToken = await TokenStorage.getAccessToken();

      // Wait a tiny bit for animation to show (optional)
      await Future.delayed(const Duration(seconds: 1));

      if (!mounted) return;

      if (storedToken != null && storedToken.isNotEmpty) {
        // Token exists → Try to fetch user profile
        final authService = AuthService();
        final userData = await authService.me();

        if (!mounted) return;

        if (userData.containsKey('error')) {
          final statusCode = userData['statusCode'];

          // 401 or 403: Invalid Token/Expired and Refresh Failed -> Logout
          if (statusCode == 401 || statusCode == 403) {
            await TokenStorage.clearTokens();
            if (!mounted) return;
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => EmailEntryScreen()),
            );
          } else {
            // Network or Server Error -> Show Retry UI
            setState(() {
              _isLoading = false;
              _errorMessage =
                  "Unable to connect to server.\nCheck your internet connection.";
            });
          }
        } else {
          // Success -> Set user in state and navigate
          final user = User.fromJson(userData);
          Provider.of<UserState>(context, listen: false).setUser(user);

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => MainNavigationScreen()),
          );
        }
      } else {
        // No token → navigate to email/login
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => EmailEntryScreen()),
        );
      }
    } catch (e) {
      // Unexpected error -> Show Retry UI
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = "An unexpected error occurred.";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Container(
          color: const Color(0xFFE4D9FF),
          width: double.infinity,
          height: double.infinity,
          child: Center(
            child: _isLoading
                ? const AnimatedBoxes()
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const AnimatedBoxes(),
                      const SizedBox(height: 32),
                      Text(
                        _errorMessage ?? "Error",
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: _checkTokenAndNavigate,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurple,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text("Retry"),
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: () async {
                          await TokenStorage.clearTokens();
                          if (!context.mounted) return;
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EmailEntryScreen(),
                            ),
                          );
                        },
                        child: const Text("Log Out"),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

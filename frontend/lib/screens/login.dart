// login.dart
import 'package:flutter/material.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  @override
  Widget build(BuildContext context) {
    // Error boundary wrapper to catch any rendering errors
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Builder(
        builder: (context) {
          try {
            return const Column(children: [Text("hello world")]);
          } catch (e) {
            // Fallback UI if there's an error
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: $e'),
                ],
              ),
            );
          }
        },
      ),
    );
  }
}

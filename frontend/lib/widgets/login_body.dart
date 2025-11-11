import 'package:flutter/material.dart';
import 'package:frontend/services/user_service.dart';
import '../screens/create_account_screen.dart';

class LoginBody extends StatefulWidget {
  const LoginBody({super.key});

  @override
  State<LoginBody> createState() => _LoginBodyState();
}

class _LoginBodyState extends State<LoginBody> {
  var _emailController = TextEditingController();
  var _passwordController = TextEditingController();
  String email = '';
  String password = '';

  @override
  void initState() {
    super.initState();

    _emailController.addListener(() {
      setState(() {
        email = _emailController.text;
      });
    });

    _passwordController.addListener(() {
      setState(() {
        password = _passwordController.text;
      });
    });
  }

  @override
  void dispose() {
    _emailController.dispose(); // Clean up
    _passwordController.dispose();
    super.dispose();
  }

    @override
    Widget build(BuildContext context) {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                filled: true,
                fillColor: Color(0xFFD9D9D9),
                border: InputBorder.none,
                hintText: "Enter username",
              ),
            ),
            const SizedBox(height: 32),

            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                filled: true,
                fillColor: Color(0xFFD9D9D9),
                border: InputBorder.none,
                hintText: "Enter email",
              ),
            ),
            const SizedBox(height: 32),
            Text(email),
            Text(password),

            Center(
              child: FloatingActionButton.extended(
                onPressed: () async {
                  await fetchPokemon();
                },
                backgroundColor: Colors.pink,
                foregroundColor: Colors.white,
                label: const Text("Login"),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),

            const SizedBox(height: 16),


            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CreateAccountScreen(),
                  ),
                );
              },
              child: Text.rich(
                TextSpan(
                  text: "No account? ",
                  style: Theme
                      .of(context)
                      .textTheme
                      .bodyLarge,
                  children: [
                    TextSpan(
                      text: "Create account",
                      style: Theme
                          .of(context)
                          .textTheme
                          .bodyLarge
                          ?.copyWith(
                        color: Colors.blueAccent,
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }
  }

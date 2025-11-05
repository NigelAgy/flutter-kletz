import 'package:flutter/material.dart';
import '../screens/home_screen.dart';
import '../screens/login_screen.dart';

class CreateAccountBody extends StatefulWidget {
  const CreateAccountBody({super.key});

  @override
  State<CreateAccountBody> createState() => _CreateAccountBodyState();
}

class _CreateAccountBodyState extends State<CreateAccountBody> {
  var emailController = TextEditingController();
  var passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [

          TextField(
            controller: emailController,
            decoration: const InputDecoration(
              filled: true,
              fillColor: Color(0xFFD9D9D9),
              border: InputBorder.none,
              hintText: "Enter your email",
            ),
          ),
          const SizedBox(height: 32),


          TextField(
            controller: passwordController,
            obscureText: true,
            decoration: const InputDecoration(
              filled: true,
              fillColor: Color(0xFFD9D9D9),
              border: InputBorder.none,
              hintText: "Enter your password",
            ),
          ),
          const SizedBox(height: 32),


          Center(
            child: FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => HomeScreen()),
                );
              },
              backgroundColor: Colors.pink,
              foregroundColor: Colors.white,
              label: const Text("Create account"),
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
                  builder: (context) => LoginScreen(),
                ),
              );
            },
            child: Text.rich(
              TextSpan(
                text: "Have an account? ",
                style: Theme.of(context).textTheme.bodyLarge,
                children: [
                  TextSpan(
                    text: "Login",
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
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

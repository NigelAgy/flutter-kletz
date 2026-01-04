import 'package:flutter/material.dart';
import 'package:frontend/screens/register_screen.dart';
import 'package:frontend/screens/verify_code_screen.dart';
import 'package:frontend/widgets/loading_button.dart';
import 'package:provider/provider.dart';
import '../viewModels/auth_state.dart';

class EmailEntryScreen extends StatelessWidget {
  const EmailEntryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthState>();

    void goToNextPage() async {
      if (!authState.validateEmail(authState.email)) {
        return;
      }
      // Returns true (verify), false (register), or null (error)
      bool? isRegistered = await authState.isEmailRegistered(authState.email);
      print("🔍 EmailEntryScreen isRegistered: $isRegistered");

      if (isRegistered == null) {
        // Error occurred, stay on page
        return;
      }

      if (isRegistered) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) =>
                VerifyCodeScreen(email: authState.email, fromRegister: false),
          ),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => RegisterScreen(email: authState.email),
          ),
        );
      }
    }

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE4D9FF), Color(0xFF000000)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.all(40),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'kletz',
                      style: TextStyle(
                        fontSize: 55,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF252325),
                      ),
                    ),
                    SizedBox(width: 10),
                    Image(image: AssetImage("assets/images/logo.png")),
                  ],
                ),
              ),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(40),
                      topRight: Radius.circular(40),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 40,
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'Enter email',
                          style: TextStyle(fontSize: 30),
                        ),
                        const SizedBox(height: 20),
                        TextField(
                          onChanged: (value) => authState.setEmail(value),
                          decoration: const InputDecoration(
                            hintText: "Email",
                            prefixIcon: Icon(Icons.mail),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(30),
                              ),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 14,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        LoadingButton(
                          text: "Next step",
                          isLoading: authState.isLoading,
                          onPressed: () {
                            goToNextPage();
                          },
                        ),
                        const SizedBox(height: 20),
                        if (authState.errorMessage.isNotEmpty)
                          Text("${authState.errorMessage}"),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

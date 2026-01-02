import 'package:flutter/material.dart';
import 'package:frontend/screens/verify_code_screen.dart';
import 'package:provider/provider.dart';
import 'package:frontend/screens/enter_email_screen.dart';
import 'package:frontend/widgets/loading_button.dart';

import '../viewModels/auth_state.dart';

class RegisterScreen extends StatelessWidget {
  final String email;

  RegisterScreen({super.key, required this.email});

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthState>();

    Future<void> handleRegister(BuildContext context) async {
      final success = await authState.register();

      if (success) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => VerifyCodeScreen(
              email: authState.email,
              fromRegister: true,
            ),
          ),
        );
        authState.resetRegistration();
      }
    }

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE4D9FF), Color(0xFF000000)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(40),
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
                    Image.asset("assets/images/logo.png"),
                  ],
                ),
              ),

              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(40),
                      topRight: Radius.circular(40),
                    ),
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 40,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text("Create Account",
                            style: TextStyle(fontSize: 30)),
                        SizedBox(height: 20),

                        Text("Email: $email",
                            style: TextStyle(fontSize: 20)),
                        SizedBox(height: 20),

                        /// USERNAME INPUT
                        TextField(
                          onChanged: authState.setUsername,
                          decoration: InputDecoration(
                            hintText: "Username",
                            prefixIcon: Icon(Icons.person),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 20, vertical: 14),
                          ),
                        ),

                        SizedBox(height: 20),

                        /// BIRTHDATE INPUT WITHOUT CONTROLLER
                        TextField(
                          readOnly: true,
                          decoration: InputDecoration(
                            hintText: authState.birthdate == null
                                ? "Date of birth"
                                : "${authState.birthdate!.day}/${authState.birthdate!.month}/${authState.birthdate!.year}",
                            prefixIcon: Icon(Icons.calendar_month),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          onTap: () async {
                            DateTime? picked = await showDatePicker(
                              context: context,
                              initialDate: DateTime(2005),
                              firstDate: DateTime(1900),
                              lastDate: DateTime.now(),
                            );

                            if (picked != null) {
                              context.read<AuthState>().setBirthdate(picked);
                            }
                          },
                        ),

                        SizedBox(height: 20),

                        if (authState.errorMessage.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Text(
                              authState.errorMessage,
                              style: TextStyle(
                                color: Colors.red,
                                fontSize: 16,
                              ),
                            ),
                          ),

                        LoadingButton(
                          text: "Next step",
                          isLoading: authState.isLoading,
                          onPressed: () => handleRegister(context),
                        ),

                        SizedBox(height: 20),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Already have an account?',
                              style: TextStyle(fontSize: 20),
                            ),
                            SizedBox(width: 5),
                            GestureDetector(
                              child: Text(
                                'Sign in',
                                style: TextStyle(
                                  color: Colors.indigo,
                                  fontSize: 20,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                              onTap: () {
                                authState.clearEmail();
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => EmailEntryScreen(),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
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

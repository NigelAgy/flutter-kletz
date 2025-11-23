import 'package:flutter/material.dart';
import 'package:frontend/screens/enter_email_screen.dart';
import 'package:frontend/screens/register_screen.dart';
import 'package:frontend/widgets/loading_button.dart';
import 'package:pinput/pinput.dart';

class VerifyCodeScreen extends StatefulWidget {
  final String email;
  final bool fromRegister;

  const VerifyCodeScreen({
    super.key,
    required this.email,
    required this.fromRegister
  });

  @override
  State<VerifyCodeScreen> createState() => _VerifyCodeScreenState();
}

class _VerifyCodeScreenState extends State<VerifyCodeScreen> {
  final TextEditingController codeController = TextEditingController();



  @override
  void dispose() {
    codeController.dispose(); // Always dispose controllers
    super.dispose();
  }

  void navigateBack() {
    if(widget.fromRegister == false){
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => EmailEntryScreen()),
      );
    }
    else{
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => RegisterScreen(email: widget.email)),
        );
    }

  }

  void submitCode(String code) {
    print("Submitted code: $code");
  }

  void resendCode(){
    print("We've resent your code to: ${widget.email}");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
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
              Padding(
                padding: const EdgeInsets.all(40),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'kletz',
                      style: TextStyle(
                        fontSize: 55,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF252325),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Image.asset("assets/images/logo.png"),
                  ],
                ),
              ),

              // MAIN FORM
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
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 40,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          "We've sent an email with your code to: ${widget.email}",
                          style: const TextStyle(fontSize: 20),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Enter 5-digit code',
                          style: TextStyle(fontSize: 30),
                        ),
                        const SizedBox(height: 20),

                        // Pinput
                        Pinput(
                          controller: codeController, // bind controller
                          length: 5,
                          keyboardType: TextInputType.number,
                          onCompleted: (code) {
                            submitCode(code);
                          },
                        ),

                        const SizedBox(height: 20),
                        LoadingButton(
                          text: "Resend code",
                          isLoading: false,
                          onPressed: () =>
                              resendCode()
                        ),
                        const SizedBox(height: 20),
                        LoadingButton(
                          text: "Back",
                          isLoading: false,
                          onPressed: () => navigateBack()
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

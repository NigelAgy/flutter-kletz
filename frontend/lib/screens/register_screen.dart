import 'package:flutter/material.dart';
import 'package:frontend/models/user.dart';
import 'package:frontend/screens/enter_email_screen.dart';
import 'package:frontend/screens/verify_code_screen.dart';
import 'package:frontend/services/user_service.dart';
import 'package:frontend/widgets/loading_button.dart';

class RegisterScreen extends StatefulWidget {
  final String email;

  const RegisterScreen({super.key, required this.email});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController dateController = TextEditingController();
  late String username;
  late String email;
  late DateTime birthdate;

  @override
  void initState() {
    nameController.addListener( ()=>
    username = nameController.text
    );
    email = widget.email;
    super.initState();
  }

  @override
  void dispose() {
    nameController.dispose();
    dateController.dispose();
    super.dispose();
  }

  void printUser() {
    String name = nameController.text;

    User newUser = new User(email: email, username: name, birthdate: birthdate);
    print(newUser.toString());
  }

  void goToVerifyCodeScreen() async {
    printUser();
    final service = UserService();
    final response = await service.register(email, username, birthdate);
    if(response.containsKey("error")){
      print(response["error"]);
      return;
    }

    if(response["verificationSent"] == true){
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) =>
            VerifyCodeScreen(email: widget.email, fromRegister: true)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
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

              // MAIN FORM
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
                    // <- fix for keyboard overflow
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 40,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text('Create Account', style: TextStyle(fontSize: 30)),

                        SizedBox(height: 20),

                        Text(
                          "Email: ${widget.email}",
                          style: TextStyle(fontSize: 20),
                        ),

                        SizedBox(height: 20),

                        // USERNAME FIELD
                        TextField(
                          controller: nameController,
                          decoration: InputDecoration(
                            hintText: "Username",
                            prefixIcon: Icon(Icons.person),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 14,
                            ),
                          ),
                        ),

                        SizedBox(height: 20),

                        // BIRTHDATE FIELD
                        TextField(
                          readOnly: true,
                          controller: dateController,
                          decoration: InputDecoration(
                            hintText: "Date of birth",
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
                              initialDate: DateTime.now(),
                              firstDate: DateTime(1900),
                              lastDate: DateTime(2100),
                            );

                            if (picked != null) {
                              birthdate = picked;
                              setState(() {
                                dateController.text =
                                    "${picked.day}/${picked.month}/${picked.year}";
                              });
                            }
                          },
                        ),

                        SizedBox(height: 20),

                        LoadingButton(
                          text: "Next step",
                          isLoading: false,
                          onPressed: () => goToVerifyCodeScreen()
                        ),

                        SizedBox(height: 20),

                        // SIGN IN LINK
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
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => EmailEntryScreen(),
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

import 'package:flutter/material.dart';
import 'package:frontend/screens/main_navigation_screen.dart';
import 'package:frontend/viewModels/general_state.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
      ChangeNotifierProvider(
        create:(_) => GeneralState(),
        child: const MyApp(),
      )

  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Social Impact',
      theme: ThemeData(

        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: MainNavigationScreen(),
      debugShowCheckedModeBanner:false,
    );
  }
}



import 'package:flutter/material.dart';
import 'challenges_screen.dart';
import 'home_screen.dart';
import 'other_users_screen.dart';

class MainNavigationScreen extends StatefulWidget {

  const MainNavigationScreen({Key? key}) : super(key: key);

  @override
  State<MainNavigationScreen> createState() => _NavigationState();
}

// 2️⃣ Define the State class
class _NavigationState extends State<MainNavigationScreen> {
  // 3️⃣ Add any state variables here

  int currentIndex = 0; //pointer for index of start screen
  final screens = [
    HomeScreen(),
    ChallengesScreen(),
    OtherUsersScreen()
  ]; //list of screens index 0 = home, etc add more

  AppBar getAppBar(int index) { // list of appbars corresponding to index (match appbar index to the screen it belongs)
    switch(index) {
      case 0: return AppBar(title: Text("Home page", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),), backgroundColor: Color(0xFF842679),);
      case 1: return AppBar(title: Text("Challenges page", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),), backgroundColor: Color(0xFF842679),);
      case 2: return AppBar(title: Text("Find Other Users", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),), backgroundColor: Color(0xFF842679),);
      default: return AppBar(title: Text('Default'));
    }
  }

  @override
  Widget build(BuildContext context) { //Main widget, put something in here if all screens should have it.
    return Scaffold(
      appBar: getAppBar(currentIndex),

      // Body shows the screen corresponding to the current index
      body: screens[currentIndex],

      // BottomNavigationBar lets the user pick the index
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        selectedItemColor: Colors.purple,   // active tab color
        unselectedItemColor: Colors.grey,   // inactive tabs
        onTap: (index) {
          setState(() {
            currentIndex = index; // update the active screen
          });
        },
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.emoji_events), label: 'Challenges Page'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Other Users'),
        ],
      ),
    );
  }
}

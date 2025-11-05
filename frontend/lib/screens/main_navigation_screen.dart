import 'package:flutter/material.dart';
import 'package:frontend/screens/bluetooth_screen.dart';
import 'package:frontend/screens/login_screen.dart';
import 'package:provider/provider.dart';
import 'challenges_screen.dart';
import 'other_users_screen.dart';
import '../generated/l10n.dart';
import '../viewModels/general_state.dart';

class MainNavigationScreen extends StatelessWidget {
  const MainNavigationScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<GeneralState>(context); // State of the whole app : general_state.dart
    final loc = S.of(context);

    final List<String> titles = <String>[
      loc.homeTab,
      loc.challengesTab,
      loc.otherUsersTab,
    ];

    final List<Widget> screens = <Widget>[
       LoginScreen(),
       ChallengesScreen(),
       OtherUsersScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          titles[state.currentIndex],
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF842679),
        actions: <Widget>[
          IconButton(
            icon: state.languageIcon,
            onPressed: () {
              state.toggleLocale();
            },
          ),
        ],
      ),
      body: screens[state.currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF273469),
        currentIndex: state.currentIndex,
        selectedItemColor: Colors.purple,
        unselectedItemColor: Colors.grey,
        onTap: (int index) {
          state.setCurrentIndex(index);
        },
        items: <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: const Icon(Icons.home),
            label: titles[0],
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.emoji_events),
            label: titles[1],
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person),
            label: titles[2],
          ),
        ],
      ),
    );
  }
}

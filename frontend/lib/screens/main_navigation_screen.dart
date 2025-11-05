import 'package:flutter/material.dart';
import 'package:frontend/screens/login.dart';
import 'package:provider/provider.dart';
import 'challenges_screen.dart';
import 'other_users_screen.dart';
import '../generated/l10n.dart';
import '../viewModels/general_state.dart';
import 'package:flutter_svg/flutter_svg.dart';

class MainNavigationScreen extends StatelessWidget {
  const MainNavigationScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<GeneralState>(
      context,
    ); // State of the whole app : general_state.dart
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
            color: Colors.black,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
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
        showSelectedLabels: false,
        showUnselectedLabels: false,
        backgroundColor: const Color(0xFF273469),
        currentIndex: state.currentIndex,
        onTap: (int index) => state.setCurrentIndex(index),
        items: [
          BottomNavigationBarItem(
            icon: state.currentIndex == 0
                ? SvgPicture.asset('assets/icons/map_pin_filled.svg')
                : SvgPicture.asset('assets/icons/map_pin.svg'),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: state.currentIndex == 1
                ? SvgPicture.asset('assets/icons/puzzle_piece_filled.svg')
                : SvgPicture.asset('assets/icons/puzzle_piece.svg'),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: state.currentIndex == 2
                ? SvgPicture.asset('assets/icons/profile_filled.svg')
                : SvgPicture.asset('assets/icons/profile.svg'),
            label: '',
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:frontend/screens/profile_screen.dart';
import 'package:frontend/styles/colors.dart';
import 'package:frontend/viewModels/auth_state.dart';
import 'package:frontend/viewModels/user_state.dart';
import 'package:frontend/widgets/point_streak_header.dart';
import 'package:provider/provider.dart';
import 'challenges_screen.dart';
import 'enter_email_screen.dart';
import 'other_users_screen.dart';
import '../generated/l10n.dart';
import '../viewModels/general_state.dart';
import 'package:flutter_svg/flutter_svg.dart';

class MainNavigationScreen extends StatelessWidget {
  const MainNavigationScreen({Key? key}) : super(key: key);

  Widget _buildSafeSvgIcon(String assetPath) {
    try {
      return SvgPicture.asset(
        assetPath,
        width: 24,
        height: 24,
        placeholderBuilder: (context) => const Icon(Icons.circle, size: 24),
      );
    } catch (e) {
      // Fallback to icon if SVG fails
      return const Icon(Icons.circle, size: 24);
    }
  }

  @override
  Widget build(BuildContext context) {

    final generalState = Provider.of<GeneralState>(context,); // State of the whole app : general_state.dart
    final userState =  Provider.of<UserState>(context,);
    final authState = Provider.of<AuthState>(context,);


    // If no user, redirect to EmailEntryScreen
    if (userState.user == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => EmailEntryScreen()),
              (route) => false,
        );
      });
      return const SizedBox.shrink();
    }

    // Safe access to localizations with fallback
    final loc = S.maybeOf(context);
    final List<String> titles = <String>[
      loc?.otherUsersTab ?? 'Other Users',
      loc?.challengesTab ?? 'Challenges',
      loc?.profileTab ?? 'Profile',
    ];

    final List<Widget> screens = <Widget>[
      const OtherUsersScreen(),
      ChallengesScreen(),
      ProfileScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          titles[generalState.currentIndex],
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        actions: <Widget>[
          IconButton(
            icon: generalState.languageIcon,
            onPressed: () {
              generalState.toggleLocale();
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.black),
            onPressed: () {
              // Clear user
              userState.clearUser();
              authState.clearEmail();
              // No need to navigate manually: MainNavigationScreen will detect user == null
            },
          ),
        ],
      ),
      body:
          Container(
            color: Colors.white,
            child: Column(
              children: [
                PointsStreakHeader(showUserInfo: generalState.currentIndex == 2),
                SizedBox(height: 20),
                Expanded(
                  child: screens[generalState.currentIndex], // takes remaining space
                ),
              ],
            ),
          ),
      bottomNavigationBar: BottomNavigationBar(
        showSelectedLabels: false,
        showUnselectedLabels: false,
        backgroundColor: appColors.darkBlue,
        currentIndex: generalState.currentIndex,
        onTap: (int index) => generalState.setCurrentIndex(index),
        items: [
          BottomNavigationBarItem(
            icon: generalState.currentIndex == 0
                ? _buildSafeSvgIcon('assets/icons/map_pin_filled.svg')
                : _buildSafeSvgIcon('assets/icons/map_pin.svg'),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: generalState.currentIndex == 1
                ? _buildSafeSvgIcon('assets/icons/puzzle_piece_filled.svg')
                : _buildSafeSvgIcon('assets/icons/puzzle_piece.svg'),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: generalState.currentIndex == 2
                ? _buildSafeSvgIcon('assets/icons/profile_filled.svg')
                  : _buildSafeSvgIcon('assets/icons/profile.svg'),
            label: '',
          ),
        ],
      ),
    );
  }
}

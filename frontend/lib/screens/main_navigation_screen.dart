import 'dart:ui';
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

  Widget _buildSafeSvgIcon(String assetPath, {Color? color}) {
    try {
      return SvgPicture.asset(
        assetPath,
        width: 24,
        height: 24,
        colorFilter: color != null
            ? ColorFilter.mode(color, BlendMode.srcIn)
            : null,
        placeholderBuilder: (context) => const Icon(Icons.circle, size: 24),
      );
    } catch (e) {
      // Fallback to icon if SVG fails
      return const Icon(Icons.circle, size: 24);
    }
  }

  @override
  Widget build(BuildContext context) {
    final generalState = Provider.of<GeneralState>(
      context,
    ); // State of the whole app : general_state.dart
    final userState = Provider.of<UserState>(context);
    final authState = Provider.of<AuthState>(context);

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
      ProfileScreen(key: UniqueKey()),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          titles[generalState.currentIndex],
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black,
            fontSize: 22,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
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
            },
          ),
        ],
      ),
      body: Container(
        color: Colors.white,
        child: Column(
          children: [
            PointsStreakHeader(showUserInfo: generalState.currentIndex == 2),
            const SizedBox(height: 20),
            Expanded(child: screens[generalState.currentIndex]),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: Colors.grey.withValues(alpha: 0.1), width: 1),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Theme(
              data: Theme.of(context).copyWith(
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                splashFactory: NoSplash.splashFactory,
              ),
              child: BottomNavigationBar(
                elevation: 0,
                backgroundColor: Colors.white,
                selectedItemColor: appColors.darkBlue,
                unselectedItemColor: Colors.grey.withValues(alpha: 0.5),
                showSelectedLabels: false,
                showUnselectedLabels: false,
                type: BottomNavigationBarType.fixed,
                currentIndex: generalState.currentIndex,
                onTap: (int index) => generalState.setCurrentIndex(index),
                items: [
                  BottomNavigationBarItem(
                    icon: _buildSafeSvgIcon(
                      'assets/icons/map_pin.svg',
                      color: Colors.grey.withValues(alpha: 0.5),
                    ),
                    activeIcon: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: appColors.darkBlue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: _buildSafeSvgIcon(
                        'assets/icons/map_pin_filled.svg',
                        color: appColors.darkBlue,
                      ),
                    ),
                    label: '',
                  ),
                  BottomNavigationBarItem(
                    icon: _buildSafeSvgIcon(
                      'assets/icons/puzzle_piece.svg',
                      color: Colors.grey.withValues(alpha: 0.5),
                    ),
                    activeIcon: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: appColors.darkBlue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: _buildSafeSvgIcon(
                        'assets/icons/puzzle_piece_filled.svg',
                        color: appColors.darkBlue,
                      ),
                    ),
                    label: '',
                  ),
                  BottomNavigationBarItem(
                    icon: _buildSafeSvgIcon(
                      'assets/icons/profile.svg',
                      color: Colors.grey.withValues(alpha: 0.5),
                    ),
                    activeIcon: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: appColors.darkBlue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: _buildSafeSvgIcon(
                        'assets/icons/profile_filled.svg',
                        color: appColors.darkBlue,
                      ),
                    ),
                    label: '',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

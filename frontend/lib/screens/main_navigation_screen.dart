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
      extendBody: true, // Allows body to extend behind the navbar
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
        backgroundColor: Colors.transparent,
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
      body: Stack(
        children: [
          Container(
            color: Colors.white,
            child: Column(
              children: [
                PointsStreakHeader(showUserInfo: generalState.currentIndex == 2),
                const SizedBox(height: 20),
                Expanded(
                  child: screens[generalState.currentIndex],
                ),
              ],
            ),
          ),
          // Gradient overlay at the bottom for smooth fade (optional, but adds polish)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 100,
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withOpacity(0.0),
                      Colors.white.withOpacity(0.0), // Keep it clean for now, or fade to white if needed
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          margin: const EdgeInsets.only(left: 24, right: 24, bottom: 24),
          height: 70, // Slightly taller for premium feel
          decoration: BoxDecoration(
            color: const Color(0xFF1A1F36), // Deep premium dark blue
            borderRadius: BorderRadius.circular(35),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(35),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05), // Subtle glass effect overlay
                  borderRadius: BorderRadius.circular(35),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildNavItem(
                      index: 0,
                      iconFilled: 'assets/icons/map_pin_filled.svg',
                      iconOutline: 'assets/icons/map_pin.svg',
                      generalState: generalState,
                    ),
                    _buildNavItem(
                      index: 1,
                      iconFilled: 'assets/icons/puzzle_piece_filled.svg',
                      iconOutline: 'assets/icons/puzzle_piece.svg',
                      generalState: generalState,
                    ),
                    _buildNavItem(
                      index: 2,
                      iconFilled: 'assets/icons/profile_filled.svg',
                      iconOutline: 'assets/icons/profile.svg',
                      generalState: generalState,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required String iconFilled,
    required String iconOutline,
    required GeneralState generalState,
  }) {
    final bool isSelected = generalState.currentIndex == index;
    
    return GestureDetector(
      onTap: () => generalState.setCurrentIndex(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: isSelected
            ? BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              )
            : BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(20),
              ),
        child: ColorFiltered(
          colorFilter: ColorFilter.mode(
            isSelected ? Color(0xFF8B5CF6) : Colors.grey.shade400, // Vibrant Purple for active, Grey for inactive
            BlendMode.srcIn,
          ),
          child: isSelected 
             ? _buildSafeSvgIcon(iconFilled)
             : _buildSafeSvgIcon(iconOutline),
        ),
      ),
    );
  }
}

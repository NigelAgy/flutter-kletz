import 'package:flutter/material.dart';
import 'package:frontend/screens/location_permission_screen.dart';
import 'package:frontend/screens/login.dart';
import 'package:provider/provider.dart';
import 'challenges_screen.dart';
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
    final state = Provider.of<GeneralState>(
      context,
    ); // State of the whole app : general_state.dart

    // Safe access to localizations with fallback
    final loc = S.maybeOf(context);
    final List<String> titles = <String>[
      loc?.homeTab ?? 'Home',
      loc?.challengesTab ?? 'Challenges',
      loc?.otherUsersTab ?? 'Other Users',
    ];

    final List<Widget> screens = <Widget>[
      LocationPermissionScreen(),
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
      body: Builder(
        builder: (context) {
          try {
            return screens[state.currentIndex];
          } catch (e) {
            // Error boundary - catch any errors after permissions
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'An error occurred',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Error: $e',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        // Force rebuild
                        state.setCurrentIndex(state.currentIndex);
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        showSelectedLabels: false,
        showUnselectedLabels: false,
        backgroundColor: const Color(0xFF273469),
        currentIndex: state.currentIndex,
        onTap: (int index) => state.setCurrentIndex(index),
        items: [
          BottomNavigationBarItem(
            icon: state.currentIndex == 0
                ? _buildSafeSvgIcon('assets/icons/map_pin_filled.svg')
                : _buildSafeSvgIcon('assets/icons/map_pin.svg'),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: state.currentIndex == 1
                ? _buildSafeSvgIcon('assets/icons/puzzle_piece_filled.svg')
                : _buildSafeSvgIcon('assets/icons/puzzle_piece.svg'),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: state.currentIndex == 2
                ? _buildSafeSvgIcon('assets/icons/profile_filled.svg')
                : _buildSafeSvgIcon('assets/icons/profile.svg'),
            label: '',
          ),
        ],
      ),
    );
  }
}

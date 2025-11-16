import 'package:flutter/material.dart';

class GeneralState extends ChangeNotifier {
  int _score = 0;
  int _currentIndex = 0;
  Widget _languageIcon = const Icon(Icons.language, size: 24);
  bool _iconInitialized = false;

  // Locale
  Locale _locale = const Locale('nl');

  GeneralState() {
    // Don't load assets synchronously in constructor - it can cause issues on iOS
    // Assets will be loaded lazily when languageIcon is accessed
  }

  Widget get languageIcon {
    // Lazy load the icon when first accessed (only once)
    if (!_iconInitialized) {
      _iconInitialized = true;
      _updateLanguageIcon();
    }
    return _languageIcon;
  }

  void _updateLanguageIcon() {
    try {
      // Use a FutureBuilder-compatible approach or load safely
      final imagePath = _locale.languageCode == 'nl'
          ? "assets/images/netherlands.png"
          : "assets/images/england_icon.png";

      _languageIcon = Image.asset(
        imagePath,
        width: 24,
        height: 24,
        errorBuilder: (context, error, stackTrace) {
          // Fallback to icon if image fails to load
          return const Icon(Icons.language, size: 24);
        },
        cacheWidth: 24,
        cacheHeight: 24,
      );
    } catch (e) {
      // If asset loading fails, use icon as fallback
      _languageIcon = const Icon(Icons.language, size: 24);
    }
  }

  int get currentIndex {
    return _currentIndex;
  }

  void setCurrentIndex(int index) {
    if (_currentIndex != index) {
      _currentIndex = index;
      notifyListeners();
    }
  }

  Locale get locale {
    return _locale;
  }

  void toggleLocale() {
    if (_locale.languageCode == 'nl') {
      _locale = const Locale('en');
    } else {
      _locale = const Locale('nl');
    }
    _updateLanguageIcon();
    notifyListeners();
  }

  int getScore() {
    return _score;
  }

  void updateScore() {
    _score++;
    notifyListeners();
  }

  void resetScore() {
    _score = 0;
    notifyListeners();
  }
}

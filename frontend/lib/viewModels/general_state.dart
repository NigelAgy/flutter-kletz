import 'package:flutter/material.dart';

class GeneralState extends ChangeNotifier {
  int _score = 0;
  int _currentIndex = 0;
  Image languageIcon = Image.asset("assets/images/netherlands.png");

  int get currentIndex {
    return _currentIndex;
  }

  void setCurrentIndex(int index) {
    if (_currentIndex != index) {
      _currentIndex = index;
      notifyListeners();
    }
  }

  // Locale
  Locale _locale = const Locale('nl');

  Locale get locale {
    return _locale;
  }

  void toggleLocale() {
    if (_locale.languageCode == 'nl') {
      _locale = const Locale('en');
      languageIcon = Image.asset("assets/images/england_icon.png");
    } else {
      _locale = const Locale('nl');
      languageIcon = Image.asset("assets/images/netherlands.png");
    }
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

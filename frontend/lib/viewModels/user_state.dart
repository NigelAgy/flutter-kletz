import 'package:flutter/material.dart';
import 'package:frontend/services/auth_service.dart';
import '../models/user.dart';

class UserState extends ChangeNotifier {
  User? _user;

  User? get user => _user;

  bool get isLoggedIn => _user != null;

  // Set user data (e.g., after login or fetching profile)
  void setUser(User newUser) {
    _user = newUser;
    notifyListeners();
  }


  void clearUser() {
    _user = null;
    final service = AuthService();
    service.logout();
    notifyListeners();
  }
}

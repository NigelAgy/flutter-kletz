import 'package:flutter/cupertino.dart';
import 'package:frontend/services/user_service.dart';

class AuthState extends ChangeNotifier {
  String email = "";
  String username = "";
  DateTime dateOfBirth = DateTime(2025 - 11 - 22);

  bool isLoading = false;
  String errorMessage = "";

  void setUsername(value) {
    username = value;
    notifyListeners();
  }

  void setEmail(value) {
    email = value;
    errorMessage = "";
    notifyListeners();
  }

  void Loading() {
    isLoading = true;
    notifyListeners();
  }

  void NotLoading() {
    isLoading = false;
    notifyListeners();
  }

  bool validateEmail(String value) {
    final RegExp pattern = RegExp(r"^[\w\.-]+@[\w\.-]+\.[a-zA-Z]{2,6}$");
    bool match = pattern.hasMatch(value);
    if(match){
      errorMessage = "";
      return true;
    }
    errorMessage = "Please enter a valid email.";
    notifyListeners();
    return false;
  }

  Future<bool> isEmailRegistered(String email) async {
    if (!validateEmail(email)) {
      return false;
    }

    try {
      Loading();
      final res = await UserService().authEmail(email);
      return res["isRegistered"] == true;

    } catch (e) {
      errorMessage = e.toString();
      return false;

    } finally {
      NotLoading();
      notifyListeners();
    }
  }
}

import 'package:flutter/cupertino.dart';
import 'package:frontend/services/auth_service.dart';

class AuthState extends ChangeNotifier {
  String email = "";
  String username = "";
  DateTime? birthdate;

  bool isLoading = false;
  String errorMessage = "";

  void clearEmail(){
    email = "";
  }

  void resetRegistration() {
    username = "";
    birthdate = null;
    errorMessage = "";
    isLoading = false;
    notifyListeners();
  }

  void setUsername(value) {
    username = value;
    notifyListeners();
  }

  void setEmail(value) {
    email = value;
    errorMessage = "";
    notifyListeners();
  }

  void setBirthdate(value){
    birthdate = value;
    errorMessage = "";
    notifyListeners();
  }

  void loading() {
    isLoading = true;
    notifyListeners();
  }

  void notLoading() {
    isLoading = false;
    notifyListeners();
  }

  bool isOldEnough(DateTime birthDate, int minAge) {
    final today = DateTime.now();

    final ageDate = DateTime(today.year - minAge, today.month, today.day);

    return birthDate.isBefore(ageDate) || birthDate.isAtSameMomentAs(ageDate);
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

  bool validateUsername(String value) {
    if (value.trim().length < 3) {
      errorMessage = "Username must be at least 3 characters.";
      notifyListeners();
      return false;
    }
    errorMessage = "";
    return true;
  }

  bool validateBirthdate(DateTime? value) {
    if (value == null) {
      errorMessage = "Please choose a birthdate.";
      notifyListeners();
      return false;
    }
    else if(!isOldEnough(value, 16)) {
      errorMessage = "You must be at least 16 years old to create an account.";
      notifyListeners();
      return false;
    }
    errorMessage = "";
    return true;
  }

  Future<bool> register() async {
    if (!validateEmail(email) ||
        !validateUsername(username) ||
        !validateBirthdate(birthdate)) {
      return false;
    }

    try {
      loading();
      final res = await AuthService().register(email, username, birthdate!);

      if (res.containsKey("error") && res["error"] != "User not found") {
        errorMessage = res["error"];
        return false;
      }
      errorMessage = ""; // clear any non-blocking error

      return res["verificationSent"] == true;

    } catch (e) {
      errorMessage = "Unexpected error: ${e.toString()}";
      return false;

    } finally {
      notLoading();
    }
  }

  Future<bool> isEmailRegistered(String email) async {
    if (!validateEmail(email)) {
      return false;
    }

    try {
      loading();
      final res = await AuthService().authEmail(email);

      if (res.containsKey("error") && res["error"] != "User not found") {
        errorMessage = res["error"];
        print(errorMessage);
        return false;
      }

      return res["isRegistered"] == true;

    } catch (e) {
      errorMessage = e.toString();
      print(errorMessage);
      return false;

    } finally {
      notLoading();
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>?> verifyCode(String code) async {
    if (code.trim().isEmpty) {
      errorMessage = "Verification code cannot be empty.";
      notifyListeners();
      return null;
    }

    try {
      loading();
      final res = await AuthService().verifyCode(email, code);

      if (res.containsKey("error")) {
        errorMessage = res["error"];
        return null;
      }

      // Clear any previous error
      errorMessage = "";
      notifyListeners();

      return {
        'user': res['user'],
        'accessToken': res['accessToken'],
        'refreshToken': res['refreshToken'],
      };
    } catch (e) {
      errorMessage = "Unexpected error: ${e.toString()}";
      notifyListeners();
      return null;
    } finally {
      notLoading();
    }
  }

}

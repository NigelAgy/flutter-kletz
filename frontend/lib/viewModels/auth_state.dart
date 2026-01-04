import 'package:flutter/cupertino.dart';
import 'package:frontend/services/auth_service.dart';

class AuthState extends ChangeNotifier {
  String email = "";
  String username = "";
  DateTime? birthdate;

  bool isLoading = false;
  String errorMessage = "";

  void clearEmail() {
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

  void setBirthdate(value) {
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
    if (match) {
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
    } else if (!isOldEnough(value, 16)) {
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

      // Check for complete network errors - don't navigate, show error
      if (res.containsKey("isNetworkError") && res["isNetworkError"] == true) {
        errorMessage = res["error"] ?? "Network error occurred";
        notifyListeners();
        return false;
      }

      // Check for validation errors (400, 409) - don't navigate, show error
      if (res.containsKey("error") &&
          res["error"] != "User not found" &&
          res["shouldNavigateToVerify"] != true) {
        errorMessage = res["error"];
        notifyListeners();
        return false;
      }

      // If verification was sent successfully, navigate to verify page
      if (res["verificationSent"] == true) {
        errorMessage = "";
        notifyListeners();
        return true;
      }

      // If server error but should navigate to verify (user might be created)
      if (res.containsKey("shouldNavigateToVerify") &&
          res["shouldNavigateToVerify"] == true) {
        errorMessage =
            ""; // Clear error, user can request resend on verify page
        notifyListeners();
        return true;
      }

      // Default: show error and don't navigate
      errorMessage = res["error"] ?? "Registration failed";
      notifyListeners();
      return false;
    } catch (e) {
      errorMessage = "Unexpected error: ${e.toString()}";
      notifyListeners();
      return false;
    } finally {
      notLoading();
    }
  }

  Future<bool?> isEmailRegistered(String email) async {
    if (!validateEmail(email)) {
      return false;
    }

    try {
      loading();
      final res = await AuthService().authEmail(email);
      print("🔍 AuthState.isEmailRegistered result: $res");

      // Network error -> Stay on page (return null)
      if (res.containsKey("isNetworkError") && res["isNetworkError"] == true) {
        print("   -> Network error detected");
        errorMessage = res["error"] ?? "Network error";
        notifyListeners();
        return null;
      }

      // Server error but should navigate (500 etc) -> Go to verify (return true)
      if (res.containsKey("shouldNavigateToVerify") &&
          res["shouldNavigateToVerify"] == true) {
        print("   -> shouldNavigateToVerify detected (500 error)");
        errorMessage = "";
        return true;
      }

      // Check for specific error that isn't "User not found"
      // If "User not found" (404), isRegistered is false.
      // If "User not verified" (400), isRegistered is true.
      if (res.containsKey("error") &&
          res["isRegistered"] != false &&
          res["isRegistered"] != true) {
        print("   -> Unknown error detected");
        // Unknown error
        errorMessage = res["error"];
        notifyListeners();
        return null;
      }

      errorMessage = "";
      final isReg = res["isRegistered"] == true;
      print("   -> returning isRegistered: $isReg");
      return isReg;
    } catch (e) {
      print("🚨 AuthState Exception: $e");
      errorMessage = "Unexpected error: ${e.toString()}";
      print(errorMessage);
      notifyListeners();
      return null;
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

  Future<bool> resendCode() async {
    if (!validateEmail(email)) return false;

    try {
      loading();
      final res = await AuthService().resendCode(email);
      
      if (res['success'] == true) {
        errorMessage = "";
        notifyListeners();
        return true;
      } else {
        errorMessage = res['error'] ?? "Failed to resend code";
        notifyListeners();
        return false;
      }
    } catch (e) {
      errorMessage = "Unexpected error: ${e.toString()}";
      notifyListeners();
      return false;
    } finally {
      notLoading();
    }
  }
}

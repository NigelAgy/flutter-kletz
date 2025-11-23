import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/user.dart';

String existingMail = "nigel@gmail.com";
String taken = "taken";

class UserService {

  Future<Map<String, dynamic>> authEmail(String email) async {
    await Future.delayed(Duration(seconds: 2));
    if (email == existingMail) {
      return {"isRegistered": true, "verificationSent": true};
    }
    return {"isRegistered": false, "verificationSent": false};
  }

  Future<Map<String, dynamic>> register(
    String email,
    String username,
    DateTime birthdate,
  ) async {
    await Future.delayed(Duration(seconds: 2));

    if (username != taken) {
      return {"verificationSent": true};
    }

    return {"error": "Username already taken", "verificationSent" : false};
  }
}

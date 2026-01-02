import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/viewModels/auth_state.dart';
import 'package:frontend/services/auth_service.dart';


class MockRegisterService extends AuthService {
  final Map<String, dynamic> response;
  MockRegisterService({required this.response});

  @override
  Future<Map<String, dynamic>> register(
      String email, String username, DateTime birthdate) async {
    return response;
  }

  @override
  Future<Map<String, dynamic>> authEmail(String email) async {
    return {"isRegistered": false}; // default
  }
}

class MockAuthService extends AuthService {
  final Map<String, dynamic> response;
  MockAuthService({required this.response});

  @override
  Future<Map<String, dynamic>> authEmail(String email) async {
    return response;
  }
}

class FailingAuthService extends AuthService {
  @override
  Future<Map<String, dynamic>> authEmail(String email) async {
    throw Exception("Network error");
  }
}

class FailingRegisterService extends AuthService {
  @override
  Future<Map<String, dynamic>> register(
      String email, String username, DateTime birthdate) async {
    throw Exception("Server exploded");
  }
}

class AuthStateWithInjectedService extends AuthState {
  final AuthService service;

  AuthStateWithInjectedService(this.service);

  @override
  Future<bool> register() async {
    if (!validateEmail(email) ||
        !validateUsername(username) ||
        !validateBirthdate(birthdate)) {
      return false;
    }

    try {
      loading();
      final res = await service.register(email, username, birthdate!);

      if (res.containsKey("error")) {
        errorMessage = res["error"];
        return false;
      }

      return res["verificationSent"] == true;
    } catch (e) {
      errorMessage = "Unexpected error: ${e.toString()}";
      return false;
    } finally {
      notLoading();
    }
  }

  @override
  Future<bool> isEmailRegistered(String email) async {
    if (!validateEmail(email)) return false;

    try {
      loading();
      final res = await service.authEmail(email);
      return res["isRegistered"] == true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      notLoading();
    }
  }
}


void main() {
  late AuthState auth;

  setUp(() {
    auth = AuthState();
  });

  test("Default values", () {
    expect(auth.email, "");
    expect(auth.username, "");
    expect(auth.birthdate, null);
    expect(auth.errorMessage, "");
    expect(auth.isLoading, false);
  });

  test("resetRegistration clears fields", () {
    auth.email = "x@x.com";
    auth.username = "user";
    auth.birthdate = DateTime(2000);
    auth.errorMessage = "error!";
    auth.isLoading = true;

    auth.resetRegistration();

    expect(auth.username, "");
    expect(auth.birthdate, null);
    expect(auth.errorMessage, "");
    expect(auth.isLoading, false);

    expect(auth.email, "x@x.com");
  });

  test("setBirthdate updates date and clears error", () {
    auth.errorMessage = "old error";
    auth.setBirthdate(DateTime(1999));
    expect(auth.birthdate, DateTime(1999));
    expect(auth.errorMessage, "");
  });

  test("validateBirthdate returns false for null", () {
    bool result = auth.validateBirthdate(null);
    expect(result, false);
    expect(auth.errorMessage, "Please choose a birthdate.");
  });

  test("validateUsername accepts valid usernames", () {
    expect(auth.validateUsername("abc"), true);
    expect(auth.errorMessage, "");
  });

  test("validateUsername rejects short usernames", () {
    expect(auth.validateUsername("ab"), false);
    expect(auth.errorMessage, "Username must be at least 3 characters.");
  });


  test("isEmailRegistered returns true if the service says so", () async {
    auth = AuthStateWithInjectedService(
      MockAuthService(response: {"isRegistered": true}),
    );

    final result = await auth.isEmailRegistered("test@example.com");

    expect(result, true);
    expect(auth.errorMessage, "");
    expect(auth.isLoading, false);
  });

  test("isEmailRegistered returns false if not registered", () async {
    auth = AuthStateWithInjectedService(
      MockAuthService(response: {"isRegistered": false}),
    );

    final result = await auth.isEmailRegistered("new@example.com");

    expect(result, false);
    expect(auth.errorMessage, "");
    expect(auth.isLoading, false);
  });

  test("isEmailRegistered invalid email fails early", () async {
    final result = await auth.isEmailRegistered("bademail");
    expect(result, false);
    expect(auth.errorMessage, "Please enter a valid email.");
  });

  test("isEmailRegistered handles exceptions", () async {
    auth = AuthStateWithInjectedService(FailingAuthService());

    final result = await auth.isEmailRegistered("test@example.com");
    expect(result, false);
    expect(auth.errorMessage, contains("Network error"));
  });

  /// ---------- register() Tests ----------

  test("register succeeds when service returns success", () async {
    auth = AuthStateWithInjectedService(
      MockRegisterService(response: {
        "verificationSent": true,
      }),
    );

    auth.email = "test@example.com";
    auth.username = "abcde";
    auth.birthdate = DateTime(2000);

    final result = await auth.register();
    expect(result, true);
    expect(auth.errorMessage, "");
    expect(auth.isLoading, false);
  });

  test("register returns false when service returns error", () async {
    auth = AuthStateWithInjectedService(
      MockRegisterService(response: {"error": "Email taken"}),
    );

    auth.email = "test@example.com";
    auth.username = "abcde";
    auth.birthdate = DateTime(2000);

    final result = await auth.register();
    expect(result, false);
    expect(auth.errorMessage, "Email taken");
    expect(auth.isLoading, false);
  });

  test("register handles exceptions", () async {
    auth = AuthStateWithInjectedService(FailingRegisterService());

    auth.email = "test@example.com";
    auth.username = "abcde";
    auth.birthdate = DateTime(2000);

    final result = await auth.register();
    expect(result, false);
    expect(auth.errorMessage, contains("Unexpected error"));
  });

  test("register fails if validation fails", () async {
    auth.email = "bademail"; // invalid email format
    auth.username = "a";  // short username
    auth.birthdate = null; // empty birthdate

    final result = await auth.register();
    expect(result, false);
    expect(auth.errorMessage.isNotEmpty, true);
  });
}

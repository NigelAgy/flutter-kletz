import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/services/auth_service.dart';

void main() {
  group("UserService Tests", () {
    final service = AuthService();

    test("authEmail detects registered email", () async {
      final res = await service.authEmail("nigel@gmail.com");
      expect(res["isRegistered"], true);
      expect(res["verificationSent"], true);
    });

    test("authEmail detects NOT registered email", () async {
      final res = await service.authEmail("notfound@mail.com");
      expect(res["isRegistered"], false);
    });
  });
}

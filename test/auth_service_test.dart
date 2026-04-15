// Unit tests for AuthService.
// Uses SharedPreferences mock so no real device storage is touched.
// Run with:  flutter test test/auth_service_test.dart --reporter expanded

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mooshu_health/services/auth_service.dart';

void main() {
  // Reset SharedPreferences mock before every test so tests don't bleed into each other
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('AuthService — login()', () {
    test('correct credentials return true', () async {
      final result = await AuthService.login('admin', 'mooshu2026');
      expect(result, isTrue);
    });

    test('wrong password returns false', () async {
      final result = await AuthService.login('admin', 'wrongpassword');
      expect(result, isFalse);
    });

    test('wrong username returns false', () async {
      final result = await AuthService.login('wronguser', 'mooshu2026');
      expect(result, isFalse);
    });

    test('both wrong return false', () async {
      final result = await AuthService.login('hacker', 'password123');
      expect(result, isFalse);
    });

    test('empty strings return false', () async {
      final result = await AuthService.login('', '');
      expect(result, isFalse);
    });

    test('credentials are case-sensitive — "Admin" is not "admin"', () async {
      final result = await AuthService.login('Admin', 'mooshu2026');
      expect(result, isFalse);
    });
  });

  group('AuthService — isLoggedIn() and logout()', () {
    test('isLoggedIn returns false before any login', () async {
      final result = await AuthService.isLoggedIn();
      expect(result, isFalse);
    });

    test('isLoggedIn returns true after a successful login', () async {
      await AuthService.login('admin', 'mooshu2026');
      final result = await AuthService.isLoggedIn();
      expect(result, isTrue);
    });

    test('isLoggedIn stays false after a failed login attempt', () async {
      await AuthService.login('admin', 'wrongpassword');
      final result = await AuthService.isLoggedIn();
      expect(result, isFalse);
    });

    test('isLoggedIn returns false after logout', () async {
      await AuthService.login('admin', 'mooshu2026');
      await AuthService.logout();
      final result = await AuthService.isLoggedIn();
      expect(result, isFalse);
    });

    test('logout is safe to call when not logged in', () async {
      // Should not throw
      await expectLater(AuthService.logout(), completes);
      final result = await AuthService.isLoggedIn();
      expect(result, isFalse);
    });

    test('login → logout → login works correctly', () async {
      await AuthService.login('admin', 'mooshu2026');
      expect(await AuthService.isLoggedIn(), isTrue);

      await AuthService.logout();
      expect(await AuthService.isLoggedIn(), isFalse);

      await AuthService.login('admin', 'mooshu2026');
      expect(await AuthService.isLoggedIn(), isTrue);
    });
  });
}

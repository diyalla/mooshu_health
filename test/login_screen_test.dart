// Widget tests for LoginScreen.
// Run with:  flutter test test/login_screen_test.dart --reporter expanded

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mooshu_health/screens/login_screen.dart';
import 'package:mooshu_health/providers/theme_provider.dart';
import 'package:mooshu_health/theme/app_theme.dart';

// ── Helper ────────────────────────────────────────────────────────────────────

Widget _wrap() => ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        routes: {
          '/home':  (_) => const Scaffold(body: Text('Home')),
          '/login': (_) => const LoginScreen(),
        },
        home: const LoginScreen(),
      ),
    );

void useFullViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 3000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

// ── Tests ─────────────────────────────────────────────────────────────────────

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('LoginScreen — rendering', () {
    testWidgets('shows MooshuHealth app name', (tester) async {
      await tester.pumpWidget(_wrap());
      await tester.pumpAndSettle();
      expect(find.text('MooshuHealth'), findsOneWidget);
    });

    testWidgets('shows Staff Portal subtitle', (tester) async {
      await tester.pumpWidget(_wrap());
      await tester.pumpAndSettle();
      expect(find.text('Staff Portal'), findsOneWidget);
    });

    testWidgets('renders Username and Password labels', (tester) async {
      await tester.pumpWidget(_wrap());
      await tester.pumpAndSettle();
      expect(find.text('Username'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
    });

    testWidgets('renders Sign In button', (tester) async {
      await tester.pumpWidget(_wrap());
      await tester.pumpAndSettle();
      expect(find.text('Sign In'), findsOneWidget);
    });

    testWidgets('shows demo credentials hint section', (tester) async {
      await tester.pumpWidget(_wrap());
      await tester.pumpAndSettle();
      expect(find.text('Demo Credentials'), findsOneWidget);
      expect(find.textContaining('mooshu2026'), findsOneWidget);
    });

    testWidgets('password field starts as obscured text', (tester) async {
      await tester.pumpWidget(_wrap());
      await tester.pumpAndSettle();
      // TextFormField → TextField → EditableText carries the obscureText flag
      final editableTexts =
          tester.widgetList<EditableText>(find.byType(EditableText)).toList();
      expect(editableTexts.length, greaterThanOrEqualTo(2));
      expect(editableTexts[1].obscureText, isTrue);
    });

    testWidgets('has a visibility toggle icon for the password field',
        (tester) async {
      await tester.pumpWidget(_wrap());
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
    });
  });

  group('LoginScreen — form validation', () {
    testWidgets('shows username required error on empty submit', (tester) async {
      useFullViewport(tester);
      await tester.pumpWidget(_wrap());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();
      expect(find.text('Username is required'), findsOneWidget);
    });

    testWidgets('shows password required when only username filled',
        (tester) async {
      useFullViewport(tester);
      await tester.pumpWidget(_wrap());
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).at(0), 'admin');
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();
      expect(find.text('Password is required'), findsOneWidget);
    });

    testWidgets('shows error message for wrong credentials', (tester) async {
      useFullViewport(tester);
      await tester.pumpWidget(_wrap());
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).at(0), 'admin');
      await tester.enterText(find.byType(TextFormField).at(1), 'wrongpassword');
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();
      expect(find.text('Incorrect username or password.'), findsOneWidget);
    });

    testWidgets('no errors shown before form is submitted', (tester) async {
      await tester.pumpWidget(_wrap());
      await tester.pumpAndSettle();
      expect(find.text('Username is required'),             findsNothing);
      expect(find.text('Incorrect username or password.'), findsNothing);
    });
  });
}

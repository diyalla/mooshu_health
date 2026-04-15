// Widget tests for the EmptyState widget.
// Run with:  flutter test test/empty_state_test.dart --reporter expanded

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mooshu_health/widgets/empty_state.dart';
import 'package:mooshu_health/theme/app_theme.dart';

// ── Helper ────────────────────────────────────────────────────────────────────

Widget _wrap(Widget child, {bool dark = false}) => MaterialApp(
      theme: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
      home: Scaffold(body: child),
    );

// ── Tests ─────────────────────────────────────────────────────────────────────

void main() {
  group('EmptyState — rendering', () {
    testWidgets('renders the provided icon', (tester) async {
      await tester.pumpWidget(_wrap(const EmptyState(
        icon: Icons.person_add_alt_rounded,
        title: 'No Patients Yet',
        message: 'Tap Add Patient to get started.',
      )));
      expect(find.byIcon(Icons.person_add_alt_rounded), findsOneWidget);
    });

    testWidgets('renders the title text', (tester) async {
      await tester.pumpWidget(_wrap(const EmptyState(
        icon: Icons.person_add_alt_rounded,
        title: 'No Patients Yet',
        message: 'Tap Add Patient to get started.',
      )));
      expect(find.text('No Patients Yet'), findsOneWidget);
    });

    testWidgets('renders the message text', (tester) async {
      await tester.pumpWidget(_wrap(const EmptyState(
        icon: Icons.person_add_alt_rounded,
        title: 'No Patients Yet',
        message: 'Tap Add Patient to get started.',
      )));
      expect(find.text('Tap Add Patient to get started.'), findsOneWidget);
    });

    testWidgets('renders correctly with a different icon and copy', (tester) async {
      await tester.pumpWidget(_wrap(const EmptyState(
        icon: Icons.note_add_rounded,
        title: 'No Records Yet',
        message: 'Tap + to add the first medical record.',
      )));
      expect(find.byIcon(Icons.note_add_rounded), findsOneWidget);
      expect(find.text('No Records Yet'),                    findsOneWidget);
      expect(find.text('Tap + to add the first medical record.'), findsOneWidget);
    });

    testWidgets('renders correctly in dark mode', (tester) async {
      await tester.pumpWidget(_wrap(
        const EmptyState(
          icon: Icons.medical_services_outlined,
          title: 'No Recent Records',
          message: 'Add a record to see activity here.',
        ),
        dark: true,
      ));
      expect(find.text('No Recent Records'), findsOneWidget);
      expect(find.byIcon(Icons.medical_services_outlined), findsOneWidget);
    });

    testWidgets('icon, title, and message all appear together', (tester) async {
      const icon    = Icons.search_off_rounded;
      const title   = 'No Results Found';
      const message = 'Try a different search term.';

      await tester.pumpWidget(_wrap(const EmptyState(
        icon: icon, title: title, message: message,
      )));

      expect(find.byIcon(icon),  findsOneWidget);
      expect(find.text(title),   findsOneWidget);
      expect(find.text(message), findsOneWidget);
    });
  });
}

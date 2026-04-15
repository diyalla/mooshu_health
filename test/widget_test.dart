// Widget tests for MooshuHealth forms.
// Run with:  flutter test test/widget_test.dart --reporter expanded

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mooshu_health/screens/add_patient_screen.dart';
import 'package:mooshu_health/models/patient.dart';
import 'package:mooshu_health/screens/add_medical_record_screen.dart';
import 'package:mooshu_health/theme/app_theme.dart';

// ── Helpers ───────────────────────────────────────────────────────────────────

Widget _wrap(Widget child) => MaterialApp(
      theme: AppTheme.lightTheme,
      home: Scaffold(body: child),
    );

Patient _patient({int age = 30}) => Patient(
      id: 'MH-TEST', name: 'Test Patient', gender: 'Male', age: age,
      phone: '416-555-1234', address: '1 Test Ave', status: 'Pending',
      bloodGroup: 'O+', primaryIssue: 'General Checkup',
      lastVisit: 'New Patient',
    );

/// Expands the test viewport to 800 × 3000 so tall forms fit entirely on
/// screen and every button is directly tappable without scrolling.
/// The tearDown resets the viewport size after each test.
void useFullViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 3000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

// ── AddPatientScreen — rendering ──────────────────────────────────────────────

void main() {
  group('AddPatientScreen — rendering', () {
    testWidgets('shows the Add Patient heading', (tester) async {
      await tester.pumpWidget(_wrap(const AddPatientScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Add Patient'), findsOneWidget);
    });

    testWidgets('renders all required field labels', (tester) async {
      await tester.pumpWidget(_wrap(const AddPatientScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Full Name *'),    findsOneWidget);
      expect(find.text('Age *'),          findsOneWidget);
      expect(find.text('Gender *'),       findsOneWidget);
      expect(find.text('Phone Number *'), findsOneWidget);
      expect(find.text('Blood Group'),    findsOneWidget);
    });

    testWidgets('Save Patient and Clear Form buttons exist', (tester) async {
      await tester.pumpWidget(_wrap(const AddPatientScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Save Patient'), findsOneWidget);
      expect(find.text('Clear Form'),   findsOneWidget);
    });

    testWidgets('Gender and Blood Group are rendered as dropdowns',
        (tester) async {
      await tester.pumpWidget(_wrap(const AddPatientScreen()));
      await tester.pumpAndSettle();
      expect(find.byType(DropdownButtonFormField<String>), findsNWidgets(2));
    });

    testWidgets('no errors shown before the form is submitted', (tester) async {
      await tester.pumpWidget(_wrap(const AddPatientScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Full name is required'), findsNothing);
      expect(find.text('Age is required'),        findsNothing);
    });
  });

  // ── AddPatientScreen — form validation ────────────────────────────────────

  group('AddPatientScreen — form validation', () {
    testWidgets('shows name required error on empty submit', (tester) async {
      useFullViewport(tester);
      await tester.pumpWidget(_wrap(const AddPatientScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save Patient'));
      await tester.pumpAndSettle();

      expect(find.text('Full name is required'), findsOneWidget);
    });

    testWidgets('shows error for name shorter than 2 characters',
        (tester) async {
      useFullViewport(tester);
      await tester.pumpWidget(_wrap(const AddPatientScreen()));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).at(0), 'A');
      await tester.tap(find.text('Save Patient'));
      await tester.pumpAndSettle();

      expect(find.text('Name must be at least 2 characters'), findsOneWidget);
    });

    testWidgets('shows error for age above 120', (tester) async {
      useFullViewport(tester);
      await tester.pumpWidget(_wrap(const AddPatientScreen()));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).at(0), 'John Doe');
      await tester.enterText(find.byType(TextFormField).at(1), '200');
      await tester.tap(find.text('Save Patient'));
      await tester.pumpAndSettle();

      expect(find.text('Enter an age between 0 and 120'), findsOneWidget);
    });

    testWidgets('age 0 is accepted as valid (newborns)', (tester) async {
      useFullViewport(tester);
      await tester.pumpWidget(_wrap(const AddPatientScreen()));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).at(1), '0');
      await tester.tap(find.text('Save Patient'));
      await tester.pumpAndSettle();

      // Age 0 is valid — no age-specific error message
      expect(find.text('Enter an age between 0 and 120'), findsNothing);
    });

    testWidgets('Clear Form resets the name field to empty', (tester) async {
      useFullViewport(tester);
      await tester.pumpWidget(_wrap(const AddPatientScreen()));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).at(0), 'Jane Smith');
      await tester.tap(find.text('Clear Form'));
      await tester.pumpAndSettle();

      final nameField =
          tester.widget<TextFormField>(find.byType(TextFormField).at(0));
      expect(nameField.controller?.text, isEmpty);
    });
  });

  // ── AddMedicalRecordScreen — rendering ────────────────────────────────────

  group('AddMedicalRecordScreen — rendering', () {
    testWidgets('shows the Add Medical Record heading', (tester) async {
      await tester.pumpWidget(
          _wrap(AddMedicalRecordScreen(patient: _patient())));
      await tester.pumpAndSettle();
      expect(find.text('Add Medical Record'), findsOneWidget);
    });

    testWidgets('renders all required field labels', (tester) async {
      await tester.pumpWidget(
          _wrap(AddMedicalRecordScreen(patient: _patient())));
      await tester.pumpAndSettle();
      expect(find.text('Record Title *'),   findsOneWidget);
      expect(find.text('Doctor Name *'),    findsOneWidget);
      expect(find.text('Clinical Notes *'), findsOneWidget);
    });

    testWidgets('renders all vitals section labels', (tester) async {
      await tester.pumpWidget(
          _wrap(AddMedicalRecordScreen(patient: _patient())));
      await tester.pumpAndSettle();
      expect(find.text('Patient Vitals'),              findsOneWidget);
      expect(find.textContaining('Blood Pressure'),    findsOneWidget);
      expect(find.textContaining('Heart Rate'),        findsOneWidget);
      expect(find.textContaining('Oxygen Saturation'), findsOneWidget);
      expect(find.textContaining('Temperature'),       findsOneWidget);
    });

    testWidgets('follow-up toggle starts as off', (tester) async {
      await tester.pumpWidget(
          _wrap(AddMedicalRecordScreen(patient: _patient())));
      await tester.pumpAndSettle();
      final sw = tester.widget<Switch>(find.byType(Switch).first);
      expect(sw.value, isFalse);
    });

    testWidgets('record type dropdown is present', (tester) async {
      await tester.pumpWidget(
          _wrap(AddMedicalRecordScreen(patient: _patient())));
      await tester.pumpAndSettle();
      expect(find.byType(DropdownButtonFormField<String>), findsOneWidget);
    });

    testWidgets('shows patient age in subtitle when age > 0', (tester) async {
      await tester.pumpWidget(
          _wrap(AddMedicalRecordScreen(patient: _patient(age: 45))));
      await tester.pumpAndSettle();
      expect(find.textContaining('Age 45'), findsOneWidget);
    });

    testWidgets('shows age-adjusted note for elderly patients (65+)',
        (tester) async {
      await tester.pumpWidget(
          _wrap(AddMedicalRecordScreen(patient: _patient(age: 68))));
      await tester.pumpAndSettle();
      expect(find.textContaining('age-adjusted'), findsOneWidget);
    });
  });

  // ── AddMedicalRecordScreen — form validation ──────────────────────────────

  group('AddMedicalRecordScreen — form validation', () {
    testWidgets('shows title required error on empty submit', (tester) async {
      useFullViewport(tester);
      await tester.pumpWidget(
          _wrap(AddMedicalRecordScreen(patient: _patient())));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save Record'));
      await tester.pumpAndSettle();

      expect(find.text('Title is required'), findsOneWidget);
    });

    testWidgets('shows doctor required error on empty submit', (tester) async {
      useFullViewport(tester);
      await tester.pumpWidget(
          _wrap(AddMedicalRecordScreen(patient: _patient())));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save Record'));
      await tester.pumpAndSettle();

      expect(find.text('Doctor name is required'), findsOneWidget);
    });

    testWidgets('shows notes required error on empty submit', (tester) async {
      useFullViewport(tester);
      await tester.pumpWidget(
          _wrap(AddMedicalRecordScreen(patient: _patient())));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save Record'));
      await tester.pumpAndSettle();

      expect(find.text('Notes are required'), findsOneWidget);
    });
  });

  // ── AddMedicalRecordScreen — live status preview ──────────────────────────

  group('AddMedicalRecordScreen — live status preview', () {
    testWidgets('enabling follow-up toggle shows Follow-up preview',
        (tester) async {
      useFullViewport(tester);
      await tester.pumpWidget(
          _wrap(AddMedicalRecordScreen(patient: _patient())));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(Switch).first);
      await tester.pumpAndSettle();

      expect(find.text('Predicted Status: Follow-up'), findsOneWidget);
    });
  });
}

// Unit tests for data models (Patient and MedicalRecord)
// These test JSON parsing, default values, and computed properties.
// Run with:  flutter test test/model_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:mooshu_health/models/patient.dart';
import 'package:mooshu_health/models/medical_record.dart';

void main() {
  // ── Patient.fromJson ───────────────────────────────────────────────────────
  group('Patient.fromJson', () {
    test('parses a complete JSON object correctly', () {
      final patient = Patient.fromJson({
        'id': 'MH-001',
        'name': 'Amina Yusuf',
        'gender': 'Female',
        'age': 34,
        'phone': '+1-416-555-0123',
        'address': '123 Main St, Toronto',
        'status': 'Stable',
        'bloodGroup': 'O+',
        'primaryIssue': 'Hypertension',
        'lastVisit': 'Apr 15, 2026',
      });

      expect(patient.id,           'MH-001');
      expect(patient.name,         'Amina Yusuf');
      expect(patient.gender,       'Female');
      expect(patient.age,          34);
      expect(patient.phone,        '+1-416-555-0123');
      expect(patient.status,       'Stable');
      expect(patient.bloodGroup,   'O+');
      expect(patient.primaryIssue, 'Hypertension');
      expect(patient.lastVisit,    'Apr 15, 2026');
    });

    test('applies default values when fields are missing', () {
      final patient = Patient.fromJson({'name': 'Test', 'gender': 'Male', 'phone': '123'});

      expect(patient.id,           '');
      expect(patient.age,          0);
      expect(patient.address,      '');
      expect(patient.status,       'Pending');   // default is now Pending, not Stable
      expect(patient.bloodGroup,   'Unknown');
      expect(patient.primaryIssue, '');
      expect(patient.lastVisit,    '');
    });

    test('handles numeric age sent as double from server', () {
      final patient = Patient.fromJson({'name': 'X', 'gender': 'M', 'phone': '1', 'age': 29.0});
      expect(patient.age, 29);
    });

    test('status defaults to Pending, not Stable', () {
      final patient = Patient.fromJson({'name': 'X', 'gender': 'M', 'phone': '1'});
      expect(patient.status, 'Pending');
      expect(patient.status, isNot('Stable'));
    });

    test('toJson round-trip preserves all fields', () {
      final original = Patient(
        id: 'MH-042', name: 'Kofi Mensah', gender: 'Male', age: 52,
        phone: '233-30-555-0199', address: 'Accra, Ghana',
        status: 'Follow-up', bloodGroup: 'AB+',
        primaryIssue: 'Diabetes', lastVisit: 'Apr 14, 2026',
      );
      final restored = Patient.fromJson(original.toJson());

      expect(restored.id,           original.id);
      expect(restored.name,         original.name);
      expect(restored.age,          original.age);
      expect(restored.status,       original.status);
      expect(restored.bloodGroup,   original.bloodGroup);
      expect(restored.primaryIssue, original.primaryIssue);
    });
  });

  // ── MedicalRecord.fromJson ─────────────────────────────────────────────────
  group('MedicalRecord.fromJson', () {
    test('parses a record with all vitals', () {
      final record = MedicalRecord.fromJson({
        '_id': '64abc123',
        'patientId': 'MH-001',
        'patientName': 'Amina Yusuf',
        'patientStatus': 'Critical',
        'date': 'Apr 15, 2026',
        'title': 'Emergency Hypertensive Crisis',
        'note': 'BP dangerously elevated.',
        'doctor': 'Dr. Okafor',
        'recordType': 'Emergency',
        'bloodPressureSystolic': 195,
        'bloodPressureDiastolic': 125,
        'heartRate': 135,
        'oxygenSaturation': 87.0,
        'temperature': 40.2,
        'followUpRecommended': false,
        'determinedStatus': 'Critical',
      });

      expect(record.id,                     '64abc123');
      expect(record.patientId,              'MH-001');
      expect(record.date,                   'Apr 15, 2026');
      expect(record.recordType,             'Emergency');
      expect(record.bloodPressureSystolic,  195);
      expect(record.bloodPressureDiastolic, 125);
      expect(record.heartRate,              135);
      expect(record.oxygenSaturation,       87.0);
      expect(record.temperature,            40.2);
      expect(record.determinedStatus,       'Critical');
    });

    test('parses a record with null vitals (old-style record)', () {
      final record = MedicalRecord.fromJson({
        '_id': '64def456',
        'patientId': 'MH-002',
        'date': 'Jan 10, 2026',
        'title': 'Annual Checkup',
        'note': 'Patient healthy.',
        'doctor': 'Dr. Smith',
      });

      expect(record.bloodPressureSystolic,  isNull);
      expect(record.bloodPressureDiastolic, isNull);
      expect(record.heartRate,              isNull);
      expect(record.oxygenSaturation,       isNull);
      expect(record.temperature,            isNull);
    });

    test('applies correct default values for missing fields', () {
      final record = MedicalRecord.fromJson({
        '_id': '64abc',
        'patientId': 'MH-001',
        'date': 'Apr 1, 2026',
        'title': 'Visit',
        'note': 'Notes.',
        'doctor': 'Dr. A',
      });

      expect(record.patientName,         '');
      expect(record.patientStatus,       'Stable');
      expect(record.recordType,          'General Checkup');
      expect(record.followUpRecommended, false);
      expect(record.determinedStatus,    isNull);
    });

    test('handles vitals sent as int from server', () {
      // Server may send integer SpO2 e.g. 98 instead of 98.0
      final record = MedicalRecord.fromJson({
        '_id': '1', 'patientId': 'MH-001', 'date': 'd', 'title': 't',
        'note': 'n', 'doctor': 'Dr',
        'oxygenSaturation': 98,
        'temperature': 37,
      });

      expect(record.oxygenSaturation, 98.0);
      expect(record.temperature,      37.0);
    });
  });

  // ── MedicalRecord computed properties ──────────────────────────────────────
  group('MedicalRecord — hasVitals', () {
    MedicalRecord _base() => MedicalRecord.fromJson({
      '_id': '1', 'patientId': 'MH-001', 'date': 'd', 'title': 't',
      'note': 'n', 'doctor': 'Dr',
    });

    test('false when no vitals recorded', () {
      expect(_base().hasVitals, isFalse);
    });

    test('true when only systolic BP is present', () {
      final r = MedicalRecord.fromJson({
        '_id': '1', 'patientId': 'P', 'date': 'd', 'title': 't', 'note': 'n',
        'doctor': 'D', 'bloodPressureSystolic': 120,
      });
      expect(r.hasVitals, isTrue);
    });

    test('true when only heart rate is present', () {
      final r = MedicalRecord.fromJson({
        '_id': '1', 'patientId': 'P', 'date': 'd', 'title': 't', 'note': 'n',
        'doctor': 'D', 'heartRate': 72,
      });
      expect(r.hasVitals, isTrue);
    });

    test('true when all vitals are present', () {
      final r = MedicalRecord.fromJson({
        '_id': '1', 'patientId': 'P', 'date': 'd', 'title': 't', 'note': 'n',
        'doctor': 'D',
        'bloodPressureSystolic': 120, 'bloodPressureDiastolic': 80,
        'heartRate': 72, 'oxygenSaturation': 98.0, 'temperature': 36.8,
      });
      expect(r.hasVitals, isTrue);
    });
  });

  group('MedicalRecord — bloodPressureDisplay', () {
    test('shows both values when both are present', () {
      final r = MedicalRecord.fromJson({
        '_id': '1', 'patientId': 'P', 'date': 'd', 'title': 't', 'note': 'n',
        'doctor': 'D', 'bloodPressureSystolic': 120, 'bloodPressureDiastolic': 80,
      });
      expect(r.bloodPressureDisplay, '120 / 80 mmHg');
    });

    test('shows dashes when both are null', () {
      final r = MedicalRecord.fromJson({
        '_id': '1', 'patientId': 'P', 'date': 'd', 'title': 't',
        'note': 'n', 'doctor': 'D',
      });
      expect(r.bloodPressureDisplay, 'Not recorded');
    });
  });
}

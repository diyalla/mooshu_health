import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/patient.dart';
import '../models/medical_record.dart';

class ApiService {
  static const String baseUrl = 'http://192.168.2.129:3000';

  // ── Patients ──────────────────────────────────────────────────────────────

  static Future<List<Patient>> fetchPatients() async {
    final res = await http.get(Uri.parse('$baseUrl/patients'));
    if (res.statusCode == 200) {
      return (jsonDecode(res.body) as List)
          .map((j) => Patient.fromJson(j as Map<String, dynamic>))
          .toList();
    }
    throw Exception('Failed to load patients');
  }

  static Future<Patient> fetchPatient(String patientId) async {
    final res = await http.get(Uri.parse('$baseUrl/patients/$patientId'));
    if (res.statusCode == 200) {
      return Patient.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
    }
    throw Exception('Failed to load patient');
  }

  static Future<Patient> addPatient({
    required String name,
    required String gender,
    required int    age,
    required String phone,
    required String address,
    required String bloodGroup,
    required String primaryIssue,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/patients'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name, 'gender': gender, 'age': age, 'phone': phone,
        'address': address, 'bloodGroup': bloodGroup, 'primaryIssue': primaryIssue,
      }),
    );
    if (res.statusCode == 201) {
      return Patient.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
    }
    throw Exception('Failed to add patient');
  }

  static Future<void> deletePatient(String patientId) async {
    final res = await http.delete(Uri.parse('$baseUrl/patients/$patientId'));
    if (res.statusCode != 200) throw Exception('Failed to delete patient');
  }

  // ── Dashboard ─────────────────────────────────────────────────────────────

  static Future<Map<String, dynamic>> fetchDashboardStats() async {
    final res = await http.get(Uri.parse('$baseUrl/dashboard'));
    if (res.statusCode == 200) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    }
    throw Exception('Failed to load dashboard stats');
  }

  static Future<void> dismissAlert({
    required String       dismissType,
    required List<dynamic> patientIds,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/alerts/dismiss'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'dismissType': dismissType, 'patientIds': patientIds}),
    );
    if (res.statusCode != 200) throw Exception('Failed to dismiss alert');
  }

  // ── Medical records ───────────────────────────────────────────────────────

  static Future<List<MedicalRecord>> fetchMedicalRecords(String patientId) async {
    final res = await http.get(Uri.parse('$baseUrl/patients/$patientId/records'));
    if (res.statusCode == 200) {
      return (jsonDecode(res.body) as List)
          .map((j) => MedicalRecord.fromJson(j as Map<String, dynamic>))
          .toList();
    }
    throw Exception('Failed to load medical records');
  }

  static Future<List<MedicalRecord>> fetchRecentRecords() async {
    final res = await http.get(Uri.parse('$baseUrl/records/recent'));
    if (res.statusCode == 200) {
      return (jsonDecode(res.body) as List)
          .map((j) => MedicalRecord.fromJson(j as Map<String, dynamic>))
          .toList();
    }
    throw Exception('Failed to load recent records');
  }

  static Future<Map<String, dynamic>> addMedicalRecord({
    required String patientId,
    required String date,
    required String title,
    required String note,
    required String doctor,
    required int    patientAge,
    String  recordType          = 'General Checkup',
    int?    bloodPressureSystolic,
    int?    bloodPressureDiastolic,
    int?    heartRate,
    double? oxygenSaturation,
    double? temperature,
    bool    followUpRecommended = false,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/patients/$patientId/records'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'date': date, 'title': title, 'note': note, 'doctor': doctor,
        'recordType': recordType,
        'bloodPressureSystolic':  bloodPressureSystolic,
        'bloodPressureDiastolic': bloodPressureDiastolic,
        'heartRate':        heartRate,
        'oxygenSaturation': oxygenSaturation,
        'temperature':      temperature,
        'followUpRecommended': followUpRecommended,
        'patientAge': patientAge,
      }),
    );
    if (res.statusCode == 201) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    }
    throw Exception('Failed to add medical record: ${res.body}');
  }

  /// Updates an existing medical record by [recordId].
  /// Re-determines the patient's status across all their records.
  static Future<Map<String, dynamic>> updateMedicalRecord({
    required String patientId,
    required String recordId,
    required String date,
    required String title,
    required String note,
    required String doctor,
    String  recordType          = 'General Checkup',
    int?    bloodPressureSystolic,
    int?    bloodPressureDiastolic,
    int?    heartRate,
    double? oxygenSaturation,
    double? temperature,
    bool    followUpRecommended = false,
  }) async {
    final res = await http.put(
      Uri.parse('$baseUrl/patients/$patientId/records/$recordId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'date': date, 'title': title, 'note': note, 'doctor': doctor,
        'recordType': recordType,
        'bloodPressureSystolic':  bloodPressureSystolic,
        'bloodPressureDiastolic': bloodPressureDiastolic,
        'heartRate':        heartRate,
        'oxygenSaturation': oxygenSaturation,
        'temperature':      temperature,
        'followUpRecommended': followUpRecommended,
      }),
    );
    if (res.statusCode == 200) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    }
    throw Exception('Failed to update record: ${res.body}');
  }

  /// Deletes a single medical record.
  /// The server recalculates the patient's status from their remaining records.
  static Future<Map<String, dynamic>> deleteMedicalRecord({
    required String patientId,
    required String recordId,
  }) async {
    final res = await http.delete(
      Uri.parse('$baseUrl/patients/$patientId/records/$recordId'),
    );
    if (res.statusCode == 200) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    }
    throw Exception('Failed to delete record: ${res.body}');
  }
}

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/patient.dart';
import '../models/medical_record.dart';

class ApiService {
  static const String baseUrl = 'http://192.168.2.129:3000';

  static Future<List<Patient>> fetchPatients() async {
    final response = await http.get(Uri.parse('$baseUrl/patients'));

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((json) => Patient.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load patients');
    }
  }

  static Future<Map<String, dynamic>> fetchDashboardStats() async {
    final response = await http.get(Uri.parse('$baseUrl/dashboard'));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load dashboard stats');
    }
  }

  static Future<void> dismissAlert({
    required String dismissType,
    required List<dynamic> patientIds,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/alerts/dismiss'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'dismissType': dismissType,
        'patientIds': patientIds,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to dismiss alert');
    }
  }

  static Future<List<MedicalRecord>> fetchMedicalRecords(String patientId) async {
    final response = await http.get(Uri.parse('$baseUrl/patients/$patientId/records'));

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((json) => MedicalRecord.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load medical records');
    }
  }

  static Future<List<MedicalRecord>> fetchRecentRecords() async {
    final response = await http.get(Uri.parse('$baseUrl/records/recent'));

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((json) => MedicalRecord.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load recent records');
    }
  }

  static Future<Patient> addPatient({
    required String name,
    required String gender,
    required int age,
    required String phone,
    required String address,
    required String bloodGroup,
    required String primaryIssue,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/patients'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'gender': gender,
        'age': age,
        'phone': phone,
        'address': address,
        'bloodGroup': bloodGroup,
        'primaryIssue': primaryIssue,
        'status': 'Stable',
      }),
    );

    if (response.statusCode == 201) {
      return Patient.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to add patient');
    }
  }

  static Future<void> addMedicalRecord({
    required String patientId,
    required String date,
    required String title,
    required String note,
    required String doctor,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/patients/$patientId/records'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'date': date,
        'title': title,
        'note': note,
        'doctor': doctor,
      }),
    );

    if (response.statusCode != 201) {
      throw Exception('Failed to add medical record');
    }
  }

  static Future<void> deletePatient(String patientId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/patients/$patientId'),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete patient');
    }
  }
}
class MedicalRecord {
  final String id;
  final String patientId;
  final String patientName;
  final String patientStatus;
  final String date;
  final String title;
  final String note;
  final String doctor;
  final String recordType;

  // Vitals — nullable because older records may not have them
  final int?    bloodPressureSystolic;
  final int?    bloodPressureDiastolic;
  final int?    heartRate;
  final double? oxygenSaturation;
  final double? temperature;
  final bool    followUpRecommended;
  final String? determinedStatus;

  MedicalRecord({
    required this.id,
    required this.patientId,
    this.patientName = '',
    this.patientStatus = 'Stable',
    required this.date,
    required this.title,
    required this.note,
    required this.doctor,
    this.recordType = 'General Checkup',
    this.bloodPressureSystolic,
    this.bloodPressureDiastolic,
    this.heartRate,
    this.oxygenSaturation,
    this.temperature,
    this.followUpRecommended = false,
    this.determinedStatus,
  });

  factory MedicalRecord.fromJson(Map<String, dynamic> json) {
    return MedicalRecord(
      id:            json['_id']?.toString() ?? '',
      patientId:     json['patientId']    ?? '',
      patientName:   json['patientName']  ?? '',
      patientStatus: json['patientStatus'] ?? 'Stable',
      date:          json['date']    ?? '',
      title:         json['title']   ?? '',
      note:          json['note']    ?? '',
      doctor:        json['doctor']  ?? '',
      recordType:    json['recordType'] ?? 'General Checkup',
      bloodPressureSystolic:  json['bloodPressureSystolic']  != null
          ? (json['bloodPressureSystolic']  as num).toInt()   : null,
      bloodPressureDiastolic: json['bloodPressureDiastolic'] != null
          ? (json['bloodPressureDiastolic'] as num).toInt()   : null,
      heartRate:        json['heartRate']        != null
          ? (json['heartRate']        as num).toInt()          : null,
      oxygenSaturation: json['oxygenSaturation'] != null
          ? (json['oxygenSaturation'] as num).toDouble()       : null,
      temperature:      json['temperature']      != null
          ? (json['temperature']      as num).toDouble()       : null,
      followUpRecommended: json['followUpRecommended'] ?? false,
      determinedStatus:    json['determinedStatus'],
    );
  }

  /// Returns a formatted blood-pressure string, e.g. "120 / 80 mmHg"
  String get bloodPressureDisplay {
    if (bloodPressureSystolic == null && bloodPressureDiastolic == null) {
      return 'Not recorded';
    }
    final s = bloodPressureSystolic  ?? '--';
    final d = bloodPressureDiastolic ?? '--';
    return '$s / $d mmHg';
  }

  bool get hasVitals =>
      bloodPressureSystolic  != null ||
      bloodPressureDiastolic != null ||
      heartRate        != null ||
      oxygenSaturation != null ||
      temperature      != null;
}

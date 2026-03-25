class MedicalRecord {
  final String date;
  final String title;
  final String note;
  final String doctor;
  final String patientId;
  final String patientName;
  final String patientStatus;

  MedicalRecord({
    required this.date,
    required this.title,
    required this.note,
    required this.doctor,
    this.patientId = '',
    this.patientName = '',
    this.patientStatus = 'Stable',
  });

  factory MedicalRecord.fromJson(Map<String, dynamic> json) {
    return MedicalRecord(
      date: json['date'] ?? '',
      title: json['title'] ?? '',
      note: json['note'] ?? '',
      doctor: json['doctor'] ?? '',
      patientId: json['patientId'] ?? '',
      patientName: json['patientName'] ?? '',
      patientStatus: json['patientStatus'] ?? 'Stable',
    );
  }
}
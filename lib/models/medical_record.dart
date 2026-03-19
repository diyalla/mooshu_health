class MedicalRecord {
  final String date;
  final String title;
  final String note;
  final String doctor;

  MedicalRecord({
    required this.date,
    required this.title,
    required this.note,
    required this.doctor,
  });

  factory MedicalRecord.fromJson(Map<String, dynamic> json) {
    return MedicalRecord(
      date: json['date'] ?? '',
      title: json['title'] ?? '',
      note: json['note'] ?? '',
      doctor: json['doctor'] ?? '',
    );
  }
}
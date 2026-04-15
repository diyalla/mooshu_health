class Patient {
  final String id;
  final String name;
  final String gender;
  final int    age;
  final String phone;
  final String address;
  final String status;
  final String bloodGroup;
  final String primaryIssue;
  final String lastVisit;

  Patient({
    required this.id,
    required this.name,
    required this.gender,
    required this.age,
    required this.phone,
    required this.address,
    required this.status,
    required this.bloodGroup,
    required this.primaryIssue,
    required this.lastVisit,
  });

  factory Patient.fromJson(Map<String, dynamic> json) {
    return Patient(
      id:           json['id']           ?? '',
      name:         json['name']         ?? '',
      gender:       json['gender']       ?? '',
      age:          (json['age'] as num?)?.toInt() ?? 0,
      phone:        json['phone']        ?? '',
      address:      json['address']      ?? '',
      status:       json['status']       ?? 'Pending', // fixed: was 'Stable'
      bloodGroup:   json['bloodGroup']   ?? 'Unknown',
      primaryIssue: json['primaryIssue'] ?? '',
      lastVisit:    json['lastVisit']    ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id, 'name': name, 'gender': gender, 'age': age,
        'phone': phone, 'address': address, 'status': status,
        'bloodGroup': bloodGroup, 'primaryIssue': primaryIssue,
        'lastVisit': lastVisit,
      };
}

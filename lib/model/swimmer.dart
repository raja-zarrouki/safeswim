// models/swimmer.dart
class Swimmer {
  String fullName;
  String age;
  String nationality;
  String phoneNumber;
  String bloodType;
  String weight;
  String height;
  List<String> medicalHistory;

  Swimmer({
    required this.fullName,
    required this.age,
    required this.nationality,
    required this.phoneNumber,
    required this.bloodType,
    required this.weight,
    required this.height,
    required this.medicalHistory,
  });
}

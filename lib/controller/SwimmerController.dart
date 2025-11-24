// controllers/swimmer_controller.dart
import 'package:flutter/cupertino.dart';

import '../model/swimmer.dart';

class SwimmerController {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  Swimmer? swimmer;

  void saveSwimmer(String fullName, String age, String nationality, String phoneNumber, String bloodType, String weight, String height, List<String> medicalHistory) {
    if (formKey.currentState!.validate()) {
      swimmer = Swimmer(
        fullName: fullName,
        age: age,
        nationality: nationality,
        phoneNumber: phoneNumber,
        bloodType: bloodType,
        weight: weight,
        height: height,
        medicalHistory: medicalHistory,
      );
      print('Swimmer saved: $swimmer');
    }
  }
}

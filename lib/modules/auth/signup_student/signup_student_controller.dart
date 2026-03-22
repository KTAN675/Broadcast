import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/repositories/auth_repo.dart';
import '../../../utils/app_toast.dart';

class SignupStudentController extends GetxController {

  final AuthRepo authRepo;

  SignupStudentController({required this.authRepo});

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final erpController = TextEditingController();
  final locationController = TextEditingController();
  final dobController = TextEditingController();
  final ageController = TextEditingController();

  String? standard;

  bool isLoading = false;

  void selectStandard(String value) {
    standard = value;
    update();
  }

  Future<void> signup() async {

    if (nameController.text.isEmpty) {
      AppToast.show("Enter your name");
      return;
    }

    if (phoneController.text.length != 10) {
      AppToast.show("Enter valid phone number");
      return;
    }

    if (erpController.text.isEmpty) {
      AppToast.show("Enter ERP ID");
      return;
    }

    if (locationController.text.isEmpty) {
      AppToast.show("Enter location");
      return;
    }

    if (dobController.text.isEmpty) {
      AppToast.show("Select date of birth");
      return;
    }

    if (standard == null) {
      AppToast.show("Select standard");
      return;
    }

    try {

      isLoading = true;
      update();

      final response = await authRepo.studentSignup(
        name: nameController.text.trim(),
        phoneNumber: phoneController.text.trim(),
        erpId: erpController.text.trim(),
        location: locationController.text.trim(),
        dob: dobController.text.trim(),
        age: ageController.text.trim(),
        standard: standard!,
        idProof: "aadhaar.jpg",
      );

      if (response.statusCode == 200 || response.statusCode == 201) {

        AppToast.show("Student account created");

        Get.back();

      } else {

        AppToast.show(response.statusText ?? "Signup failed");

      }

    } catch (e) {

      AppToast.show("Something went wrong");

    } finally {

      isLoading = false;
      update();

    }
  }

  void onDateSelected(DateTime date) {

    int age = DateTime.now().year - date.year;

    if (DateTime.now().month < date.month ||
        (DateTime.now().month == date.month &&
            DateTime.now().day < date.day)) {
      age--;
    }

    ageController.text = age.toString();

    update();
  }

  @override
  void onClose() {

    nameController.dispose();
    phoneController.dispose();
    erpController.dispose();
    locationController.dispose();
    dobController.dispose();
    ageController.dispose();

    super.onClose();
  }
}
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/repositories/auth_repo.dart';
import '../../../utils/app_toast.dart';

class SignupTeacherController extends GetxController {

  final AuthRepo authRepo;

  SignupTeacherController({required this.authRepo});

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final erpController = TextEditingController();
  final degreeController = TextEditingController();

  String? education;
  String? subject;

  bool isLoading = false;

  void selectEducation(String value) {
    education = value;
    update();
  }

  void selectSubject(String value) {
    subject = value;
    update();
  }

  Future<void> signup() async {

    if (nameController.text.isEmpty) {
      AppToast.show("Enter full name");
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

    if (education == null) {
      AppToast.show("Select education");
      return;
    }

    if (degreeController.text.isEmpty) {
      AppToast.show("Enter degree");
      return;
    }

    if (subject == null) {
      AppToast.show("Select subject");
      return;
    }

    try {

      isLoading = true;
      update();

      final response = await authRepo.teacherSignup(
        name: nameController.text.trim(),
        phoneNumber: phoneController.text.trim(),
        erpId: erpController.text.trim(),
        education: education!,
        degree: degreeController.text.trim(),
        subject: subject!,
        idProof: "aadhaar.jpg",
      );

      if (response.statusCode == 200 || response.statusCode == 201) {

        AppToast.show("Teacher account created");

        Get.back(); // returns to login screen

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

  @override
  void onClose() {

    nameController.dispose();
    phoneController.dispose();
    erpController.dispose();
    degreeController.dispose();

    super.onClose();
  }
}
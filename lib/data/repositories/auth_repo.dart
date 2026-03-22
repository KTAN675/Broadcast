import 'dart:developer';

import 'package:get/get.dart';

import '../../constant/api_constant.dart';
import '../../core/network/api_client.dart';

class AuthRepo {

  final ApiClient apiClient;

  AuthRepo({required this.apiClient});

  /// ===============================
  /// TEACHER SIGNUP
  /// ===============================
  Future<Response> teacherSignup({
    required String name,
    required String phoneNumber,
    required String erpId,
    required String education,
    required String degree,
    required String subject,
    String? idProof,
  }) async {

    final body = {
      "name": name,
      "phone_number": phoneNumber,
      "erp_id": erpId,
      "education": education,
      "degree": degree,
      "subject_taught": subject,
      "id_proof": idProof,
    };

    try {

      final Response response = await apiClient.postData(
        ApiConstants.teacherSignup,
        body,
        contentType: "application/json",
      );

      if (response.statusCode == 200 || response.statusCode == 201) {

        log("Teacher signup success");

        return response;

      } else {

        log("Teacher signup failed: ${response.statusText}");

        return response;

      }

    } catch (e) {

      log("Teacher signup error: $e");

      return Response(
        statusCode: 500,
        statusText: e.toString(),
      );

    }

  }

  /// ===============================
  /// STUDENT SIGNUP
  /// ===============================
  Future<Response> studentSignup({
    required String name,
    required String phoneNumber,
    required String erpId,
    required String location,
    required String dob,
    required String age,
    required String standard,
    String? idProof,
  }) async {

    final body = {
      "name": name,
      "phone_number": phoneNumber,
      "erp_id": erpId,
      "location": location,
      "date_of_birth": dob,
      "age": age,
      "standard": standard,
      "id_proof": idProof,
    };

    try {

      final Response response = await apiClient.postData(
        ApiConstants.studentSignup,
        body,
        contentType: "application/json",
      );

      if (response.statusCode == 200 || response.statusCode == 201) {

        log("Student signup success");

        return response;

      } else {

        log("Student signup failed: ${response.statusText}");

        return response;

      }

    } catch (e) {

      log("Student signup error: $e");

      return Response(
        statusCode: 500,
        statusText: e.toString(),
      );

    }

  }

  /// ===============================
  /// VERIFY OTP (LOGIN)
  /// ===============================
  Future<Response> verifyOtp({
    required String phoneNumber,
    required String role,
  }) async {

    final body = {
      "phone_number": phoneNumber,
      "role": role,
    };

    try {

      log("VERIFY OTP REQUEST");
      log(body.toString());

      final Response response = await apiClient.postData(
        ApiConstants.verifyOtp,
        body,
        contentType: "application/json",
      );

      log("VERIFY OTP RESPONSE");
      log(response.body.toString());

      return response;

    } catch (e) {

      log("VERIFY OTP ERROR: $e");

      return Response(
        statusCode: 500,
        statusText: e.toString(),
      );

    }

  }

}
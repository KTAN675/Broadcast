import 'package:get/get.dart';
import '../../core/network/api_client.dart';

class StudentRepo {

  final ApiClient apiClient;

  StudentRepo({required this.apiClient});

  /// Get all students of teacher
  Future<Response> getStudents() async {
    return await apiClient.getData(
      "/teacher/students",
    );
  }

  /// Get students of a specific batch
  Future<Response> getBatchStudents(int batchId) async {
    return await apiClient.getData(
      "/batch/$batchId/students",
    );
  }

  /// Get all batches the logged-in student is enrolled in (student role only).
  /// Returns: { success, batches: [{ id, name, Teachers: [...] }] }
  Future<Response> getStudentBatches() async {
    return await apiClient.getData('/student/batches');
  }

  /// Get full student profile + shared batches.
  /// Backend returns: name, erp_id, phone_number, location,
  /// date_of_birth, standard, profile_image, shared_batches.
  Future<Response> getStudentById(int studentId) async {
    return await apiClient.postData(
      "/student/get-student",
      {"student_id": studentId},
      contentType: "application/json",
    );
  }
}
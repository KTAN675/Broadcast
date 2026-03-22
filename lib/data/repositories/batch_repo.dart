import 'package:get/get.dart';
import '../../core/network/api_client.dart';

class BatchRepo {
  final ApiClient apiClient;

  BatchRepo({required this.apiClient});

  // ── Teacher ────────────────────────────────────────────────────────────────
  Future<Response> getTeacherBatches() async {
    return await apiClient.getData("/batch/teacher-batches");
  }

  // ── Student ────────────────────────────────────────────────────────────────
  Future<Response> getStudentBatches() async {
    return await apiClient.getData("/student/batches");
  }

  /// Returns the batch detail for a student, including the list of teachers.
  /// POST /student/batch-details  { "batch_id": batchId }
  Future<Response> getStudentBatchDetails(int batchId) async {
    return await apiClient.postData(
      "/student/batch-details",
      {"batch_id": batchId},
      contentType: "application/json",
    );
  }

  Future<Response> getBatchDetails(int batchId) async {
    return await apiClient.postData(
      "/batch/details",
      {"batch_id": batchId},
      contentType: "application/json",
    );
  }
}
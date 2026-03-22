import 'package:get/get.dart';
import '../../core/network/api_client.dart';

class ReminderRepo {
  final ApiClient apiClient;

  ReminderRepo({required this.apiClient});

  Future<Response> getNotices() async {
    return await apiClient.getData("/notice/list");
  }

  Future<Response> sendReminder(int noticeId) async {
    return await apiClient.postData(
      "/reminder/send",
      {"notice_id": noticeId},
      contentType: "application/json",
    );
  }
}
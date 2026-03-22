import 'package:get/get.dart';
import '../../core/network/api_client.dart';

class NoticeRepo {

  final ApiClient apiClient;

  NoticeRepo({required this.apiClient});

  Future<Response> createNotice(Map<String, dynamic> body) async {
    return await apiClient.postData(
      "/notice/create",
      body,
      contentType: "application/json",
    );
  }

}
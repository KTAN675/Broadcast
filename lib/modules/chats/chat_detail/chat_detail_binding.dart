import 'package:get/get.dart';
import '../../../data/models/chat_model.dart';
import 'chat_detail_controller.dart';

class ChatDetailBinding extends Bindings {
  @override
  void dependencies() {
    final chat = Get.arguments as ChatModel;
    Get.put(ChatDetailController(chat));
  }
}
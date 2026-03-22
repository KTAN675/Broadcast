import 'package:get/get.dart';
import '../../../../data/models/chat_model.dart';
import 'contact_info_controller.dart';

class ContactInfoBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ContactInfoController>(
          () => ContactInfoController(Get.arguments as ChatModel),
    );
  }
}
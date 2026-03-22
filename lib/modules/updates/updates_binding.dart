import 'package:get/get.dart';
import 'updates_controller.dart';

class UpdatesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<UpdatesController>(() => UpdatesController());
  }
}
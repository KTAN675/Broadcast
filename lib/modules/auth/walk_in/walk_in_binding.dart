import 'package:get/get.dart';
import 'walk_in_controller.dart';

class WalkInBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<WalkInController>(() => WalkInController());
  }
}
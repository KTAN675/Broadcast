import 'package:get/get.dart';
import '../../../routes/app_routes.dart';

class WalkInController extends GetxController {

  String? selectedRole;

  void selectRole(String role) {
    if (selectedRole == role) {
      // tapping the same role again -> unselect
      selectedRole = null;
    } else {
      // select new role
      selectedRole = role;
    }

    update();
  }

  void continueFlow() {

    if (selectedRole == "teacher") {
      Get.toNamed(AppRoutes.login, arguments: "teacher");
    } else if (selectedRole == "student") {
      Get.toNamed(AppRoutes.login, arguments: "student");
    }

  }

}
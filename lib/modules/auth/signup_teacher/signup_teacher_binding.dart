import 'package:get/get.dart';
import '../../../data/repositories/auth_repo.dart';
import 'signup_teacher_controller.dart';

class SignupTeacherBinding extends Bindings {

  @override
  void dependencies() {

    Get.lazyPut<SignupTeacherController>(
          () => SignupTeacherController(
        authRepo: Get.find<AuthRepo>(),
      ),
    );

  }

}
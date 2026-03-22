import 'package:get/get.dart';
import '../../../data/repositories/auth_repo.dart';
import 'signup_student_controller.dart';

class SignupStudentBinding extends Bindings {

  @override
  void dependencies() {

    Get.lazyPut<SignupStudentController>(
          () => SignupStudentController(
        authRepo: Get.find<AuthRepo>(),
      ),
    );

  }

}
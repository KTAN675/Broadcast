import 'package:get/get.dart';
import '../widgets/app_confirm_dialog.dart';

class DialogHelper {

  static void confirm({
    required String title,
    required String message,
    required Function onConfirm,
    String confirmText = "Confirm",
  }) {

    Get.dialog(
      AppConfirmDialog(
        title: title,
        message: message,
        confirmText: confirmText,
        onConfirm: () => onConfirm(),
      ),
    );

  }

}
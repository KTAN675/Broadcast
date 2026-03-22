import 'package:get/get.dart';
import '../../../core/network/api_client.dart';
import '../../../data/repositories/reminder_repo.dart';
import 'reminders_controller.dart';

class RemindersBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ReminderRepo>(          // ADD THIS
          () => ReminderRepo(apiClient: Get.find<ApiClient>()),
    );
    Get.lazyPut<RemindersController>(() => RemindersController());
  }
}
import 'package:get/get.dart';
import '../updates/updates_controller.dart';
import '../../data/models/batch_model.dart';

class CommunitiesController extends GetxController {

  final UpdatesController updatesController = Get.find<UpdatesController>();

  List<String> subjects = [
    "All Subject",
    "Maths",
    "English",
    "Drawing",
  ];

  List<String> selectedSubjects = [];

  // ── Delegates directly to UpdatesController ───────────────────────────────
  // No separate fetch needed — UpdatesController already handles
  // cache-first loading and background sync for batches.

  List<BatchModel> get batches   => updatesController.batches;
  bool get isLoading             => updatesController.isLoading;
  bool get isOffline             => updatesController.isOffline;

  // ── Refresh ───────────────────────────────────────────────────────────────
  // Triggers a fresh server sync on UpdatesController, which will
  // update this screen automatically since batches is a passthrough getter.

  @override
  Future<void> refresh() => updatesController.fetchBatches();

  // ── Subject filter ────────────────────────────────────────────────────────

  void toggleSubject(String subject) {
    if (subject == "All Subject") {
      selectedSubjects.clear();
      selectedSubjects.add(subject);
    } else {
      selectedSubjects.remove("All Subject");
      if (selectedSubjects.contains(subject)) {
        selectedSubjects.remove(subject);
      } else {
        selectedSubjects.add(subject);
      }
    }
    update();
  }

  void clearFilter() {
    selectedSubjects.clear();
    update();
  }

  void applyFilter() {
    Get.back();
  }
}
import 'package:get/get.dart';
import '../controllers/exercise_history_controller.dart';

class ExerciseHistoryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ExerciseHistoryController>(
      () => ExerciseHistoryController(),
    );
  }
}

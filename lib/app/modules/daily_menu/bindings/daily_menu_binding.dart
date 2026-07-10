import 'package:get/get.dart';
import '../controllers/daily_menu_controller.dart';

class DailyMenuBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DailyMenuController>(() => DailyMenuController());
  }
}

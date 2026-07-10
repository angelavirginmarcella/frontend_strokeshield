import 'package:get/get.dart';

import '../controllers/healthy_food_controller.dart';

class HealthyFoodBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HealthyFoodController>(
      () => HealthyFoodController(),
    );
  }
}

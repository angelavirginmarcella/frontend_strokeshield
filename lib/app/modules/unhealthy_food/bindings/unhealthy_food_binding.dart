import 'package:get/get.dart';

import '../controllers/unhealthy_food_controller.dart';

class UnhealthyFoodBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HealthyFoodController>(
      () => HealthyFoodController(),
    );
  }
}

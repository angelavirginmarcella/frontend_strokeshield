import 'package:get/get.dart';

import '../controllers/senam_controller.dart';

class SenamBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SenamController>(
      () => SenamController(),
    );
  }
}

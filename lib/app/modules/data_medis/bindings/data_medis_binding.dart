import 'package:get/get.dart';

import '../controllers/data_medis_controller.dart';

class DataMedisBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DataMedisController>(
      () => DataMedisController(),
    );
  }
}

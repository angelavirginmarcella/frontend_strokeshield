import 'package:flutter_capstoness/app/modules/home/controllers/home_controller.dart';
import 'package:get/get.dart';

class MakananBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(() => HomeController());
  }
}

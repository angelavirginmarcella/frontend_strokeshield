import 'package:get/get.dart';

import '../controllers/bar_chart_history_controller.dart';

class BarChartHistoryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<BarChartHistoryController>(
      () => BarChartHistoryController(),
    );
  }
}

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../services/api_service.dart';

class BarChartHistoryController extends GetxController {
  final RxList<Map<String, dynamic>> history = <Map<String, dynamic>>[].obs;
  final apiService = Get.find<ApiService>();

  @override
  void onInit() {
    super.onInit();
    fetchHistory();
  }

  Future<void> fetchHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('user_id');

      if (userId != null) {
        final data = await apiService.getScreeningHistory(userId);
        history.assignAll(data);
      } else {
        throw Exception('User ID tidak ditemukan');
      }
    } catch (e) {
      print('Error fetch history: $e');
    }
  }
}

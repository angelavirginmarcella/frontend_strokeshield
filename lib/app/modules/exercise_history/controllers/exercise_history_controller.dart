import 'package:flutter_capstoness/app/services/api_service.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ExerciseHistoryController extends GetxController {
  final ApiService apiService = Get.find<ApiService>();
  var isLoading = true.obs;
  var exerciseHistoryData = <Map<String, dynamic>>[].obs;
  var errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchHistory();
  }

  Future<void> fetchHistory() async {
    try {
      isLoading(true);
      errorMessage('');
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('user_id'); 

      if (userId == null) {
        errorMessage('User ID tidak ditemukan. Silakan login ulang.');
        return;
      }

      final data = await apiService.getSenamHistory(userId);
      exerciseHistoryData.assignAll(data);
    } catch (e) {
      errorMessage(e.toString());
    } finally {
      isLoading(false);
    }
  }
}

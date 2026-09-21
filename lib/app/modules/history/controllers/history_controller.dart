import 'dart:convert';
import 'package:flutter_capstoness/app/services/api_service.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class HistoryController extends GetxController {
  var historyData = <Map<String, dynamic>>[].obs;
  var isLoading = true.obs;

  String get baseUrl => Get.find<ApiService>().baseUrl;

  @override
  void onInit() {
    super.onInit();
    fetchHistory();
  }

  Future<void> fetchHistory() async {
    try {
      isLoading(true);
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('user_id'); // Ambil dari login response

      if (userId == null) {
        Get.snackbar("Error", "User belum login");
        return;
      }

      final url = Uri.parse("$baseUrl/api/screening-history/$userId");
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        historyData.value = List<Map<String, dynamic>>.from(data['data']);
      } else {
        Get.snackbar("Gagal", "Gagal mengambil riwayat");
      }
    } catch (e) {
      Get.snackbar("Error", "Terjadi kesalahan: $e");
    } finally {
      isLoading(false);
    }
  }
}

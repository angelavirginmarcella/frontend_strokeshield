import 'dart:convert';
import 'package:flutter_capstoness/app/services/api_service.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class DailyMenuController extends GetxController {
  var menuData = <String, List<Map<String, String>>>{}.obs;
  var isLoading = true.obs;
  var errorMessage = ''.obs;
  int get menuIndex => DateTime.now().day % 2;

  Map<String, String> getMenuForCondition(List<Map<String, String>> menuList) {
    if (menuList.isEmpty) return {'pagi': '', 'siang': '', 'malam': '', 'tanggal': ''};
    final nowStr = DateTime.now().toIso8601String().split('T')[0];
    // Prioritaskan menu untuk tanggal hari ini
    final todayMenu = menuList.firstWhere(
      (m) => m['tanggal'] == nowStr,
      orElse: () => menuList.first, // Jika tidak ada hari ini, ambil yang terbaru diinputkan
    );
    return todayMenu;
  }

  @override
  void onInit() {
    super.onInit();
    fetchMenuFromAPI();
  }

  Future<void> fetchMenuFromAPI() async {
    try {
      isLoading(true);
      errorMessage('');
      final apiService = Get.find<ApiService>();
      final url = Uri.parse('${apiService.baseUrl}/api/menu');
      final response = await http.get(url).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = jsonDecode(response.body);
        final Map<String, List<Map<String, String>>> grouped = {};

        for (var item in jsonData) {
          final String kondisi = item['kondisi']?.toString() ?? 'Lainnya';
          if (!grouped.containsKey(kondisi)) {
            grouped[kondisi] = [];
          }

          grouped[kondisi]!.add(<String, String>{
            'pagi': item['menu_pagi']?.toString() ?? '',
            'siang': item['menu_siang']?.toString() ?? '',
            'malam': item['menu_malam']?.toString() ?? '',
            'tanggal': item['tanggal']?.toString() ?? '',
          });
        }

        menuData.value = grouped;
      } else {
        errorMessage('Gagal mengambil data dari API (${response.statusCode})');
        print('Gagal mengambil data dari API: ${response.statusCode}');
      }
    } catch (e) {
      errorMessage('Gagal terhubung ke server. Pastikan server aktif dan IP sudah benar.');
      print('Error fetchMenuFromAPI: $e');
    } finally {
      isLoading(false);
    }
  }
}

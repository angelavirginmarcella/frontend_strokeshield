import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class DailyMenuController extends GetxController {
  var menuData = <String, List<Map<String, String>>>{}.obs;
  int get menuIndex => DateTime.now().day % 2;

  @override
  void onInit() {
    super.onInit();
    fetchMenuFromAPI();
  }

  Future<void> fetchMenuFromAPI() async {
    try {
      final response = await http.get(Uri.parse('https://burro-growing-falcon.ngrok-free.app/api/menu')); // ganti dengan IP Flask kamu
      if (response.statusCode == 200) {
        final List<dynamic> jsonData = jsonDecode(response.body);
        final Map<String, List<Map<String, String>>> grouped = {};

        for (var item in jsonData) {
          final kondisi = item['kondisi'];
          if (!grouped.containsKey(kondisi)) {
            grouped[kondisi] = [];
          }

          grouped[kondisi]!.add({
            'pagi': item['menu_pagi'] ?? '',
            'siang': item['menu_siang'] ?? '',
            'malam': item['menu_malam'] ?? '',
          });
        }

        menuData.value = grouped;
      } else {
        print('Gagal mengambil data dari API');
      }
    } catch (e) {
      print('Error: $e');
    }
  }
}

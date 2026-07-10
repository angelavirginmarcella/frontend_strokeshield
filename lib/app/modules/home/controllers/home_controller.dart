import 'dart:convert';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_capstoness/app/modules/user_controller.dart';
import '../../../routes/app_pages.dart';
import '../../../services/api_service.dart';

class HomeController extends GetxController {
  var selectedIndex = 0.obs;
  
  // Riwayat screening dan status loading
  final RxList<Map<String, dynamic>> history = <Map<String, dynamic>>[].obs;
  var isLoading = true.obs;
  
  // Metrik aktif untuk visualisasi grafik
  var activeMetric = 'tekanan_darah'.obs; // 'tekanan_darah', 'kolestrol', 'gula_darah', 'berat_badan', 'bmi'
  
  final apiService = Get.find<ApiService>();

  void changeTab(int index) {
    selectedIndex.value = index;
  }

  @override
  void onInit() {
    super.onInit();
    checkAuthAndFetch();
  }

  // Melakukan validasi sesi aktif (JWT token) sebelum memuat konten beranda
  Future<void> checkAuthAndFetch() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token') ?? prefs.getString('token');
      final userId = prefs.getString('user_id');

      if (token == null || token.isEmpty || userId == null || isJwtExpired(token)) {
        // Jika sesi tidak valid, alihkan paksa ke halaman Landing Page
        Get.offAllNamed(Routes.LANDING_PAGE);
        return;
      }

      // Sesi valid! Sinkronkan username di UserController agar selamat datang sesuai
      final name = prefs.getString('user_name');
      final email = prefs.getString('user_email') ?? '';
      Get.find<UserController>().setUsername(name ?? (email.isNotEmpty ? email : 'Pengguna'));

      String photo = prefs.getString('user_photo_$email') ?? prefs.getString('user_photo') ?? '';
      Get.find<UserController>().setUserPhoto(photo);

      // Ambil data riwayat screening
      fetchHistoryWithSession(userId);
    } catch (e) {
      print('Error in checkAuthAndFetch: $e');
      Get.offAllNamed(Routes.LANDING_PAGE);
    }
  }

  Future<void> fetchHistory() async {
    // Dipanggil saat klik tombol penyegaran, verifikasi ulang sesi
    checkAuthAndFetch();
  }

  Future<void> fetchHistoryWithSession(String userId) async {
    try {
      isLoading(true);
      final data = await apiService.getScreeningHistory(userId);
      history.assignAll(data);
    } catch (e) {
      print('Error fetch history with session: $e');
    } finally {
      isLoading(false);
    }
  }

  // Pemeriksaan kedaluwarsa JWT secara offline
  bool isJwtExpired(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return true;
      
      String payload = parts[1];
      int normalizedLength = payload.length + (4 - payload.length % 4) % 4;
      payload = payload.padRight(normalizedLength, '=');
      
      final decoded = utf8.decode(base64Url.decode(payload));
      final Map<String, dynamic> payloadMap = jsonDecode(decoded);
      
      if (payloadMap.containsKey('exp')) {
        final exp = payloadMap['exp'] as int;
        final expiryDate = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
        return DateTime.now().isAfter(expiryDate);
      }
      return false;
    } catch (_) {
      return true;
    }
  }

  // Konversi aman nilai dynamic ke double
  double _toDouble(dynamic val) {
    if (val == null) return 0.0;
    if (val is num) return val.toDouble();
    return double.tryParse(val.toString()) ?? 0.0;
  }

  // Mendapatkan riwayat screening diurutkan secara kronologis (terlama ke terbaru)
  List<Map<String, dynamic>> get chronologicalHistory {
    return history.reversed.toList();
  }

  // Mendapatkan data koordinat grafik FlSpot untuk fl_chart
  List<FlSpot> getChartSpots(String metric) {
    List<FlSpot> spots = [];
    final sortedHistory = chronologicalHistory;
    
    for (int i = 0; i < sortedHistory.length; i++) {
      final item = sortedHistory[i];
      if (item['input'] == null) continue;
      final input = item['input'] as Map<String, dynamic>;
      
      double value = 0.0;
      if (metric == 'tekanan_darah') {
        value = _toDouble(input['tekanan_darah']);
      } else if (metric == 'kolestrol') {
        value = _toDouble(input['kolestrol']);
      } else if (metric == 'gula_darah') {
        value = _toDouble(input['gula_darah']);
      } else if (metric == 'berat_badan') {
        value = _toDouble(input['berat_badan']);
      } else if (metric == 'bmi') {
        final berat = _toDouble(input['berat_badan']);
        final tinggi = _toDouble(input['tinggi_badan']);
        if (berat > 0 && tinggi > 0) {
          final tinggiM = tinggi / 100.0;
          value = berat / (tinggiM * tinggiM);
        }
      }
      
      if (value > 0) {
        spots.add(FlSpot(i.toDouble(), double.parse(value.toStringAsFixed(1))));
      }
    }
    return spots;
  }

  // Mendapatkan statistik (rata-rata, tertinggi, terendah) metrik terpilih
  Map<String, double> getStats(String metric) {
    final spots = getChartSpots(metric);
    if (spots.isEmpty) return {'avg': 0.0, 'max': 0.0, 'min': 0.0};
    
    final values = spots.map((spot) => spot.y).toList();
    final sum = values.reduce((a, b) => a + b);
    final avg = sum / values.length;
    final max = values.reduce((a, b) => a > b ? a : b);
    final min = values.reduce((a, b) => a < b ? a : b);
    
    return {'avg': avg, 'max': max, 'min': min};
  }

  // Mendapatkan label tanggal di sumbu-X berdasarkan indeks FlSpot.x
  String getBottomLabel(double value) {
    int idx = value.toInt();
    final sortedHistory = chronologicalHistory;
    if (idx >= 0 && idx < sortedHistory.length) {
      final dateStr = sortedHistory[idx]['tanggal'];
      if (dateStr != null) {
        try {
          final tgl = DateTime.parse(dateStr);
          return DateFormat('dd/MM').format(tgl);
        } catch (_) {
          return '';
        }
      }
    }
    return '';
  }
}

import 'dart:convert';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_capstoness/app/modules/user_controller.dart';
import 'package:flutter_capstoness/app/services/fcm_service.dart';

class SplashController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    _startSplashScreen();
  }

  @override
  void onReady() {
    super.onReady();
    // Meminta izin notifikasi setelah UI siap (agar tidak hang)
    Get.put(FcmService()).init();
  }

  Future<void> _startSplashScreen() async {
    // Tampilkan Splash Screen selama 2.5 detik
    await Future.delayed(const Duration(milliseconds: 2500));

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token') ?? prefs.getString('token');
      final email = prefs.getString('user_email');
      final name = prefs.getString('user_name');
      final userId = prefs.getString('user_id');

      // 1. Cek apakah user masih memiliki sesi login aktif (belum logout & token valid)
      if (token != null && token.isNotEmpty && userId != null && userId.isNotEmpty) {
        if (!isJwtExpired(token)) {
          Get.find<UserController>().setUsername(name ?? email ?? 'Pengguna');
          if (prefs.getString('user_photo') != null) {
            Get.find<UserController>().setUserPhoto(prefs.getString('user_photo')!);
          }
          Get.offAllNamed('/home');
          return;
        }
      }

      // 2. Jika belum login atau sesi expired -> langsung ke halaman login
      Get.offAllNamed('/login');
    } catch (e) {
      print("Error checking session on splash screen: $e");
      Get.offAllNamed('/login');
    }
  }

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
}

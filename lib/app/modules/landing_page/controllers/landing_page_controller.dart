import 'dart:convert';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_capstoness/app/modules/user_controller.dart';

class LandingPageController extends GetxController {
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    checkExistingSession();
  }

  Future<void> checkExistingSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token') ?? prefs.getString('token');
      final email = prefs.getString('user_email');
      final name = prefs.getString('user_name');

      if (token != null && token.isNotEmpty) {
        if (!isJwtExpired(token)) {
          // Token valid! Atur username dan langsung arahkan ke beranda
          Get.find<UserController>().setUsername(name ?? email ?? '');
          Get.offAllNamed('/home');
          return;
        }
      }
    } catch (e) {
      print("Error checking session on landing page: $e");
    }
  }

  // Helper untuk memeriksa apakah JWT token sudah kedaluwarsa (expired) secara offline
  bool isJwtExpired(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return true;
      
      String payload = parts[1];
      // Normalisasi padding base64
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


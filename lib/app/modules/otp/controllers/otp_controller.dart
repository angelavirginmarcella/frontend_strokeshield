import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class OtpController extends GetxController {
  final email = ''.obs;
  final otpController = TextEditingController();
  final isLoading = false.obs;

   final String baseUrl = "https://burro-growing-falcon.ngrok-free.app"; // Ganti dengan base URL API-mu
  // final String baseUrl =
     // "http://192.168.18.5:5000"; // Ganti dengan base URL API-mu

  @override
  void onInit() {
    super.onInit();
    email.value = Get.arguments?['email'] ?? '';
  }

  Future<void> verifyOtp() async {
    final otp = otpController.text.trim();

    if (otp.length != 6) {
      Get.snackbar(
        "Error",
        "Kode OTP harus 6 digit",
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    isLoading.value = true;
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/api/verify-otp"),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({"email": email.value, "otp": otp}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        Get.snackbar(
          "Berhasil",
          data['message'] ?? "OTP valid",
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        // Arahkan ke halaman login setelah verifikasi sukses
        Future.delayed(const Duration(seconds: 1), () {
          Get.offAllNamed(
            '/login',
          ); // atau gunakan Routes.LOGIN jika memakai routing GetX
        });
      } else {
        Get.snackbar(
          "Gagal",
          data['message'] ?? "OTP tidak valid",
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        "Error",
        "Terjadi kesalahan: ${e.toString()}",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    otpController.dispose();
    super.onClose();
  }
}

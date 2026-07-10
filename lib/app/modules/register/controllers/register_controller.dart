import 'package:flutter/material.dart';
import '../../../services/api_service.dart';
import 'package:get/get.dart';

class RegisterController extends GetxController {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final isLoading = false.obs;

  final apiService = Get.find<ApiService>();

  void registerUser() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      Get.snackbar('Error', 'Semua field wajib diisi');
      return;
    }

    isLoading.value = true;

    try {
      final response = await apiService.register(
        nama: name,
        email: email,
        password: password,
      );

      if (response['status'] == 'success') {
        Get.snackbar('Berhasil', response['message']);
        Future.delayed(Duration(seconds: 1), () {
          Get.toNamed('/otp', arguments: {"email": email});
        });
      } else {
        Get.snackbar('Gagal Registrasi', response['message']);
      }
    } catch (e) {
      Get.snackbar('Error', 'Terjadi kesalahan saat registrasi');
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}

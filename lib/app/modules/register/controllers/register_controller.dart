import 'package:flutter/material.dart';
import '../../../services/api_service.dart';
import 'package:get/get.dart';

class RegisterController extends GetxController {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final tanggalLahirController = TextEditingController();
  final tinggiBadanController = TextEditingController();
  final jenisKelamin = ''.obs;

  final isLoading = false.obs;

  final apiService = Get.find<ApiService>();

  void registerUser() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;
    final tanggalLahir = tanggalLahirController.text.trim();
    final tinggiBadan = tinggiBadanController.text.trim();
    final jk = jenisKelamin.value;

    print("Registering user: $name, $email, $tanggalLahir, $tinggiBadan, $jk");

    if (name.isEmpty || email.isEmpty || password.isEmpty || tanggalLahir.isEmpty || jk.isEmpty || tinggiBadan.isEmpty) {
      print("Validation failed: empty fields");
      Get.snackbar('Error', 'Semua field wajib diisi');
      return;
    }

    final passwordRegex = RegExp(r'^(?=.*[A-Z])(?=.*\d)(?=.*[\W_]).+$');
    if (!passwordRegex.hasMatch(password)) {
      print("Validation failed: password policy");
      Get.snackbar('Error', 'Password harus mengandung huruf besar, angka, dan tanda baca');
      return;
    }

    print("Validation passed. Sending request to API...");
    isLoading.value = true;

    try {
      print("Calling apiService.register...");
      final response = await apiService.register(
        nama: name,
        email: email,
        password: password,
        tanggalLahir: tanggalLahir,
        jenisKelamin: jk,
        tinggiBadan: tinggiBadan,
      );
      print("API Response: \$response");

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
    tanggalLahirController.dispose();
    tinggiBadanController.dispose();
    super.onClose();
  }
}

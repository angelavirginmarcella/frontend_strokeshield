import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_capstoness/app/services/api_service.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class ResetPasswordView extends StatefulWidget {
  @override
  State<ResetPasswordView> createState() => _ResetPasswordViewState();
}

class _ResetPasswordViewState extends State<ResetPasswordView> {
  final otpController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();

  final RxBool obscure1 = true.obs;
  final RxBool obscure2 = true.obs;
  final RxString errorText = ''.obs;

  late String email;

  @override
  void initState() {
    super.initState();
    email = Get.arguments['email'];
  }

  Future<void> _resetPassword() async {
    final otp = otpController.text.trim();
    final password = passwordController.text.trim();
    final confirm = confirmController.text.trim();

    if (otp.isEmpty || password.isEmpty || confirm.isEmpty) {
      errorText.value = 'Semua field wajib diisi';
      return;
    } else if (password.length < 6) {
      errorText.value = 'Password minimal 6 karakter';
      return;
    } else if (password != confirm) {
      errorText.value = 'Password tidak sama';
      return;
    }

    try {
      final apiService = Get.find<ApiService>();
      final response = await http.post(
        Uri.parse('${apiService.baseUrl}/api/reset-password'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": email,
          "otp": otp,
          "new_password": password,
        }),
      );

      final result = jsonDecode(response.body);
      if (response.statusCode == 200 && result['status'] == 'success') {
        Get.snackbar("Berhasil", "Password berhasil direset",
            backgroundColor: Colors.green[100], colorText: Colors.black);
        Get.offAllNamed('/login');
      } else {
        Get.snackbar("Gagal", result['message'] ?? 'Terjadi kesalahan',
            backgroundColor: Colors.red[100], colorText: Colors.black);
      }
    } catch (e) {
      Get.snackbar("Error", "Gagal terhubung ke server",
          backgroundColor: Colors.red[100], colorText: Colors.black);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Reset Password'), backgroundColor: Colors.pink),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        child: Column(
          children: [
            TextField(
              controller: otpController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: 'Kode OTP',
                prefixIcon: Icon(Icons.security),
              ),
            ),
            const SizedBox(height: 20),
            Obx(() => TextField(
                  controller: passwordController,
                  obscureText: obscure1.value,
                  decoration: InputDecoration(
                    hintText: 'Password Baru',
                    prefixIcon: Icon(Icons.lock),
                    suffixIcon: IconButton(
                      icon: Icon(
                          obscure1.value ? Icons.visibility_off : Icons.visibility),
                      onPressed: () => obscure1.value = !obscure1.value,
                    ),
                  ),
                )),
            const SizedBox(height: 20),
            Obx(() => TextField(
                  controller: confirmController,
                  obscureText: obscure2.value,
                  decoration: InputDecoration(
                    hintText: 'Konfirmasi Password',
                    prefixIcon: Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                          obscure2.value ? Icons.visibility_off : Icons.visibility),
                      onPressed: () => obscure2.value = !obscure2.value,
                    ),
                  ),
                )),
            const SizedBox(height: 10),
            Obx(() => errorText.value.isNotEmpty
                ? Text(errorText.value,
                    style: TextStyle(color: Colors.red))
                : SizedBox.shrink()),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _resetPassword,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pink,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('Reset Password'),
            ),
          ],
        ),
      ),
    );
  }
}

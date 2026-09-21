import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_capstoness/app/services/api_service.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class ForgotPasswordView extends StatelessWidget {
  final TextEditingController emailController = TextEditingController();
  final RxString errorText = ''.obs;

  final emailRegex = RegExp(r"^[a-zA-Z0-9._%+-]+@[a-z0-9.-]+\.[a-z]{2,}$");

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.pink,
        title: const Text('Lupa Password'),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28.0, vertical: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Masukkan email Anda untuk menerima kode OTP reset password',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            Obx(() => TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  onChanged: (value) {
                    if (value.isEmpty) {
                      errorText.value = 'Email tidak boleh kosong';
                    } else if (!emailRegex.hasMatch(value.trim())) {
                      errorText.value = 'Format email tidak valid';
                    } else {
                      errorText.value = '';
                    }
                  },
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.email, color: Colors.pink),
                    hintText: 'Email',
                    errorText: errorText.value.isEmpty ? null : errorText.value,
                    filled: true,
                    fillColor: Colors.grey[100],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                  ),
                )),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () async {
                final email = emailController.text.trim();
                if (email.isEmpty || !emailRegex.hasMatch(email)) {
                  errorText.value = 'Masukkan email yang valid';
                  return;
                }

                try {
                  final apiService = Get.find<ApiService>();
                  final response = await http.post(
                    Uri.parse('${apiService.baseUrl}/api/forgot-password'),
                    headers: {"Content-Type": "application/json"},
                    body: jsonEncode({"email": email}),
                  );

                  final result = jsonDecode(response.body);
                  if (response.statusCode == 200 && result['status'] == 'success') {
                    Get.snackbar("Berhasil", "Kode OTP telah dikirim ke $email",
                        backgroundColor: Colors.green[100], colorText: Colors.black);
                    Get.toNamed('/reset-password', arguments: {'email': email});
                  } else {
                    Get.snackbar("Gagal", result['message'] ?? 'Terjadi kesalahan',
                        backgroundColor: Colors.red[100], colorText: Colors.black);
                  }
                } catch (e) {
                  Get.snackbar("Error", "Tidak dapat terhubung ke server",
                      backgroundColor: Colors.red[100], colorText: Colors.black);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pink,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30)),
              ),
              child: const Text('Kirim OTP'),
            ),
          ],
        ),
      ),
    );
  }
}

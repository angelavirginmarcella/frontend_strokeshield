import 'package:flutter/material.dart';
import 'package:flutter_capstoness/app/modules/otp/controllers/otp_controller.dart';
import 'package:get/get.dart';


class OtpView extends GetView<OtpController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Verifikasi OTP")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "Masukkan 6 digit kode OTP yang dikirim ke email Anda.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: controller.otpController,
              maxLength: 6,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: "Kode OTP",
                counterText: '',
              ),
            ),
            const SizedBox(height: 24),
            Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              return ElevatedButton(
                onPressed: () {
                  if (controller.otpController.text.trim().length != 6) {
                    Get.snackbar("Error", "Kode OTP harus 6 digit.",
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: Colors.red,
                        colorText: Colors.white);
                  } else {
                    controller.verifyOtp();
                  }
                },
                child: const Text("Verifikasi"),
              );
            }),
          ],
        ),
      ),
    );
  }
}

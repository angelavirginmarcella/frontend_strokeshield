import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/landing_page_controller.dart';

class LandingPage extends GetView<LandingPageController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30.0, vertical: 40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo
              Image.asset(
                'assets/images/logo_stroke.png',
                height: 150,
              ),
              const SizedBox(height: 30),

              // Judul
              Text(
                'STROKE SHIELD',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.pink[700],
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 10),

              // Deskripsi aplikasi
              Text(
                'Aplikasi untuk membantu pencegahan dan deteksi dini stroke melalui edukasi dan pemantauan risiko kesehatan. Didesain untuk mendukung gaya hidup sehat dan mencegah stroke sejak dini.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey[700],
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 40),

              // Tombol Login
              ElevatedButton.icon(
                onPressed: () {
                  Get.toNamed('/login');
                },
                icon: Icon(Icons.login),
                label: Text('Login'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pinkAccent,
                  foregroundColor: Colors.white,
                  minimumSize: Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 3,
                ),
              ),
              const SizedBox(height: 16),

              // Tombol Sign Up
              OutlinedButton.icon(
                onPressed: () {
                  Get.toNamed('/register');
                },
                icon: Icon(Icons.person_add, color: Colors.pink),
                label: Text(
                  'Sign Up',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.pink[600],
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  minimumSize: Size(double.infinity, 50),
                  side: BorderSide(color: Colors.pink),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // Footer/Informasi kecil
              Text(
                'Versi 1.0 • Dibuat untuk mendukung kesehatan masyarakat',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[500], fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

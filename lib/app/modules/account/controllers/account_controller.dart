import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_capstoness/app/modules/user_controller.dart';
import 'package:flutter_capstoness/app/services/api_service.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AccountController extends GetxController {
  var username = ''.obs;
  var email = ''.obs;
  var password = ''.obs;
  var profileImagePath = ''.obs;
  var tanggalLahir = ''.obs;
  var jenisKelamin = ''.obs;
  var tinggiBadan = ''.obs;

  late TextEditingController usernameController;
  late TextEditingController emailController;
  late TextEditingController passwordController;
  late TextEditingController tanggalLahirController;
  late TextEditingController tinggiBadanController;

  final userController = Get.find<UserController>();

  @override
  void onInit() {
    super.onInit();
    usernameController = TextEditingController();
    emailController = TextEditingController();
    passwordController = TextEditingController();
    tanggalLahirController = TextEditingController();
    tinggiBadanController = TextEditingController();
    _loadUserData();
  }

  void _loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    username.value = prefs.getString('user_name') ?? 'Pengguna';
    email.value = prefs.getString('user_email') ?? '';
    password.value = prefs.getString('user_password') ?? '';
    tanggalLahir.value = prefs.getString('user_tanggal_lahir') ?? '';
    jenisKelamin.value = prefs.getString('user_jenis_kelamin') ?? '';
    tinggiBadan.value = prefs.getString('user_tinggi_badan') ?? '';
    
    // Muat foto secara cerdas berdasarkan key spesifik email untuk persistensi multi-user
    if (email.value.isNotEmpty) {
      profileImagePath.value = prefs.getString('user_photo_${email.value}') ?? prefs.getString('user_photo') ?? '';
    } else {
      profileImagePath.value = prefs.getString('user_photo') ?? '';
    }

    usernameController.text = username.value;
    emailController.text = email.value;
    passwordController.text = password.value;
    tanggalLahirController.text = tanggalLahir.value;
    tinggiBadanController.text = tinggiBadan.value;

    userController.setUsername(username.value);
  }

  void saveProfile() async {
    final nameVal = usernameController.text.trim();
    final emailVal = emailController.text.trim();
    final passwordVal = passwordController.text.trim();
    final tanggalLahirVal = tanggalLahirController.text.trim();
    final tinggiBadanVal = tinggiBadanController.text.trim();
    final jenisKelaminVal = jenisKelamin.value;

    if (nameVal.isEmpty || emailVal.isEmpty) {
      Get.snackbar('Error', 'Nama dan Email tidak boleh kosong');
      return;
    }

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('user_id');

      if (userId == null) {
        Get.snackbar('Error', 'Sesi Anda tidak valid. Silakan login kembali.');
        return;
      }

      String? base64Photo;
      if (profileImagePath.value.isNotEmpty &&
          !profileImagePath.value.startsWith('http') &&
          !profileImagePath.value.startsWith('https') &&
          profileImagePath.value.length < 1000) { // Jika berupa file path lokal, bukan base64
        final file = File(profileImagePath.value);
        if (file.existsSync()) {
          final bytes = await file.readAsBytes();
          base64Photo = base64.encode(bytes);
        }
      }

      // Kirim permintaan pembaruan data & password ke Flask backend database
      final apiService = Get.find<ApiService>();
      final response = await apiService.updateProfile(
        userId: userId,
        nama: nameVal,
        email: emailVal,
        password: passwordVal,
        fotoProfil: base64Photo,
        tanggalLahir: tanggalLahirVal,
        jenisKelamin: jenisKelaminVal,
        tinggiBadan: tinggiBadanVal,
      );

      if (response['status'] == 'success') {
        // Jika penyimpanan backend sukses, sinkronkan ke SharedPreferences lokal
        await prefs.setString('user_name', nameVal);
        await prefs.setString('user_email', emailVal);
        await prefs.setString('user_password', passwordVal);
        await prefs.setString('user_tanggal_lahir', tanggalLahirVal);
        await prefs.setString('user_jenis_kelamin', jenisKelaminVal);
        await prefs.setString('user_tinggi_badan', tinggiBadanVal);
        
        if (profileImagePath.value.isNotEmpty) {
          final photoToSave = base64Photo ?? profileImagePath.value;
          await prefs.setString('user_photo_${emailVal}', photoToSave);
          await prefs.setString('user_photo', photoToSave);
          if (base64Photo != null) {
            profileImagePath.value = base64Photo;
          }
          userController.setUserPhoto(photoToSave);
        }

        username.value = nameVal;
        email.value = emailVal;
        password.value = passwordVal;
        tanggalLahir.value = tanggalLahirVal;
        jenisKelamin.value = jenisKelaminVal;
        tinggiBadan.value = tinggiBadanVal;

        userController.setUsername(username.value);

        _addToHistory('✏️ Edit profil & password pada ${_formatDateTime(DateTime.now())}');

        Get.snackbar('Berhasil', 'Data profil & password telah diperbarui');
      } else {
        Get.snackbar('Gagal', response['message'] ?? 'Gagal memperbarui profil di server');
      }
    } catch (e) {
      print('Error saving profile: $e');
      Get.snackbar('Error', 'Terjadi kesalahan saat menyimpan perubahan: $e');
    }
  }

  void logout() async {
    // Logout dari Google dan Firebase agar sesi terhapus dan bisa memilih akun Google lagi
    try {
      await GoogleSignIn().disconnect(); // disconnect memastikan pemilihan ulang akun
      await GoogleSignIn().signOut();
      await FirebaseAuth.instance.signOut();
    } catch (e) {
      print('Error logging out from Google/Firebase: $e');
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    _addToHistory('🚪 Logout pada ${_formatDateTime(DateTime.now())}');

    // Jangan hapus history, hanya hapus data login secara menyeluruh
    await prefs.remove('access_token');
    await prefs.remove('token');
    await prefs.remove('user_id');
    await prefs.remove('user_email');
    await prefs.remove('user_name');
    await prefs.remove('user_password');
    await prefs.remove('user_photo');
    await prefs.remove('user_tanggal_lahir');
    await prefs.remove('user_jenis_kelamin');
    await prefs.remove('user_tinggi_badan');
    
    profileImagePath.value = '';

    Get.offAllNamed('/login');
  }

  void _addToHistory(String entry) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> history = prefs.getStringList('user_history') ?? [];
    history.insert(0, entry);
    await prefs.setStringList('user_history', history);
  }

  void showHistoryDialog(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> history = prefs.getStringList('user_history') ?? [];

    Get.defaultDialog(
      title: 'Riwayat Aktivitas',
      content: SizedBox(
        width: double.maxFinite,
        height: 250,
        child: history.isEmpty
            ? const Center(child: Text('Belum ada riwayat'))
            : ListView.builder(
                itemCount: history.length,
                itemBuilder: (context, index) => ListTile(
                  leading: Icon(Icons.access_time, color: Colors.blueGrey),
                  title: Text(history[index]),
                ),
              ),
      ),
      textCancel: "Tutup",
      textConfirm: "Hapus Riwayat",
      confirmTextColor: Colors.white,
      onConfirm: () async {
        await prefs.remove('user_history');
        Get.back();
        Get.snackbar('Riwayat Dihapus', 'Semua riwayat telah dihapus');
      },
    );
  }

  String _formatDateTime(DateTime dt) {
    return '${dt.year}-${_twoDigit(dt.month)}-${_twoDigit(dt.day)} '
           '${_twoDigit(dt.hour)}:${_twoDigit(dt.minute)}:${_twoDigit(dt.second)}';
  }

  String _twoDigit(int val) => val.toString().padLeft(2, '0');
}

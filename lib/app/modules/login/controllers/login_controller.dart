import 'dart:io';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_capstoness/app/modules/user_controller.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:device_info_plus/device_info_plus.dart';

import '../../../services/api_service.dart'; // Sesuaikan path jika beda

class LoginController extends GetxController {
  final apiService = Get.find<ApiService>();
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  void loginUser() async {
    final email = usernameController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      Get.snackbar('Error', 'Email dan password wajib diisi');
      return;
    }

    try {
      final response = await apiService.login(email: email, password: password);

      if (response['status'] == 'success') {
        final data = response['data'];
        final token = data['access_token'];

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('access_token', token);
        await prefs.setString('user_email', email);
        await prefs.setString('user_password', password);
        await prefs.setString('user_id', data['id']);

        if (data['tanggal_lahir'] != null) {
          await prefs.setString('user_tanggal_lahir', data['tanggal_lahir'].toString());
        }
        if (data['jenis_kelamin'] != null) {
          await prefs.setString('user_jenis_kelamin', data['jenis_kelamin'].toString());
        }

        if (data['foto_profil'] != null && data['foto_profil'].toString().isNotEmpty) {
          final photoStr = data['foto_profil'].toString();
          await prefs.setString('user_photo_$email', photoStr);
          await prefs.setString('user_photo', photoStr);
        }

        // ⬇ Periksa apakah nama sudah diedit manual sebelumnya
        final existingName = prefs.getString('user_name');
        if (existingName == null ||
            existingName == '' ||
            existingName == email) {
          await prefs.setString('user_name', data['nama'] ?? email);
        }

        // ⬇ Tambahkan ke riwayat login
        final deviceName = await _getDeviceName();
        List<String> history = prefs.getStringList('user_history') ?? [];
        history.insert(
          0,
          '📱 Login dari $deviceName pada ${_prettyDateTime(DateTime.now())}',
        );
        await prefs.setStringList('user_history', history);

        Get.find<UserController>().setUsername(
          prefs.getString('user_name') ?? email,
        );
        Get.offAllNamed('/home');
      } else {
        Get.snackbar('Gagal', response['message'] ?? 'Login gagal');
      }
    } catch (e) {
      Get.snackbar('Error', 'Terjadi kesalahan saat login');
    }
  }

  Future<void> loginWithGoogle() async {
  try {
    final GoogleSignInAccount? googleUser =
        await GoogleSignIn(
          clientId:
              '636011420760-j38mr8soc86ulukhjqgicfhce7co4q7d.apps.googleusercontent.com',
        ).signIn();

    if (googleUser == null) return;

    await Future.delayed(Duration(milliseconds: 300)); // Delay opsional

    final auth = await googleUser.authentication;
    final idToken = auth.idToken;

    if (idToken == null || idToken.isEmpty) {
      print("❌ idToken kosong");
      Get.snackbar('Error', 'ID Token kosong, coba klik lagi');
      return;
    }

    final resp = await apiService.loginWithGoogle(idToken);

    if (resp['status'] == 'success') {
      final prefs = await SharedPreferences.getInstance();

      String safeString(dynamic val) => val == null ? '' : val.toString();

      final token = resp['data']['access_token'] ?? '';
      final userName = safeString(resp['data']['nama']);

      await prefs.setString('access_token', token);
      await prefs.setString('user_email', safeString(resp['data']['email']));
      await prefs.setString('user_password', '');
      await prefs.setString('user_id', safeString(resp['data']['id']));

      final existingName = prefs.getString('user_name');
      if (existingName == null ||
          existingName == '' ||
          existingName == safeString(resp['data']['email'])) {
        await prefs.setString('user_name', userName);
      }

      await prefs.setString(
        'user_photo',
        safeString(resp['data']['foto_profil']),
      );

      final deviceName = await _getDeviceName();
      List<String> history = prefs.getStringList('user_history') ?? [];
      history.insert(
        0,
        '📱 Login Google dari $deviceName pada ${_prettyDateTime(DateTime.now())}',
      );
      await prefs.setStringList('user_history', history);

      Get.find<UserController>().setUsername(
        prefs.getString('user_name') ?? userName,
      );
      Get.offAllNamed('/home');
    } else {
      Get.snackbar('Login Gagal', resp['message'] ?? 'Gagal');
    }
  } catch (e) {
    print("❌ Exception saat login Google: $e");
    Get.snackbar('Error', e.toString());
  }
}


  Future<void> logoutAll() async {
    try {
      await GoogleSignIn(
        // clientId: '391329665299-um4tem0f6f3q5n2r715rltmsm5b2cnrf.apps.googleusercontent.com',
      ).signOut();

      await FirebaseAuth.instance.signOut();

      final prefs = await SharedPreferences.getInstance();

      // Simpan riwayat sebelum clear
      final history = prefs.getStringList('user_history') ?? [];

      // Simpan nama user lama
      final userName = prefs.getString('user_name');
      final userEmail = prefs.getString('user_email');

      await prefs.clear();

      // Kembalikan riwayat & nama terakhir
      await prefs.setStringList('user_history', history);
      if (userName != null) await prefs.setString('user_name', userName);
      if (userEmail != null) await prefs.setString('user_email', userEmail);

      print("Logout all successful");
    } catch (e) {
      print("Logout all error: $e");
    }
  }

  @override
  void onInit() {
    super.onInit();
    _checkAndRedirectIfLoggedIn();
  }

  void _checkAndRedirectIfLoggedIn() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token') ?? prefs.getString('token');
      if (token != null && token.isNotEmpty) {
        if (!_isJwtExpired(token)) {
          final name = prefs.getString('user_name');
          final email = prefs.getString('user_email');
          Get.find<UserController>().setUsername(name ?? email ?? '');
          Get.offAllNamed('/home');
        }
      }
    } catch (_) {}
  }

  // Cek kedaluwarsa JWT secara offline
  bool _isJwtExpired(String token) {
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

  // Ambil nama perangkat
  Future<String> _getDeviceName() async {
    final deviceInfo = DeviceInfoPlugin();
    if (Platform.isAndroid) {
      final androidInfo = await deviceInfo.androidInfo;
      return androidInfo.model;
    } else if (Platform.isIOS) {
      final iosInfo = await deviceInfo.iosInfo;
      return iosInfo.utsname.machine;
    }
    return 'Perangkat Tidak Dikenal';
  }

  // Format waktu cantik
  String _prettyDateTime(DateTime dt) {
    final bulan = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    final tanggal = '${dt.day} ${bulan[dt.month - 1]} ${dt.year}';
    final jam = '${_twoDigit(dt.hour)}:${_twoDigit(dt.minute)}';
    return '$tanggal, pukul $jam';
  }

  String _twoDigit(int val) => val.toString().padLeft(2, '0');
}

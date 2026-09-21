import 'package:flutter_capstoness/app/services/api_service.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ScreeningController extends GetxController {
  RxString result = 'HASIL PREDIKSI'.obs;

  // Text controllers
  final tekananDarah = TextEditingController();
  final kolesterol = TextEditingController();
  final gulaDarah = TextEditingController();
  final riwayatKeluarga = TextEditingController();
  final merokok = TextEditingController();
  final polaMakan = TextEditingController();
  final aktivitasFisik = TextEditingController();
  final umur = TextEditingController();
  final jenisKelamin = TextEditingController();
  final beratBadan = TextEditingController();
  final tinggiBadan = TextEditingController();
  final bmi = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    print("ScreeningController onInit dipanggil!");
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    print("Mulai memuat data dari SharedPreferences...");
    final prefs = await SharedPreferences.getInstance();
    final userTanggalLahir = prefs.getString('user_tanggal_lahir');
    final userJenisKelamin = prefs.getString('user_jenis_kelamin');
    final userTinggiBadan = prefs.getString('user_tinggi_badan');

    print("Data dari SharedPreferences -> Tgl Lahir: \$userTanggalLahir, Jenis Kelamin: \$userJenisKelamin, Tinggi: \$userTinggiBadan");

    if (userJenisKelamin != null && userJenisKelamin.isNotEmpty) {
      jenisKelamin.text = userJenisKelamin;
      print("Jenis Kelamin diset ke: \$userJenisKelamin");
    }

    if (userTanggalLahir != null && userTanggalLahir.isNotEmpty) {
      try {
        final dob = DateTime.parse(userTanggalLahir);
        final today = DateTime.now();
        int age = today.year - dob.year;
        if (today.month < dob.month || (today.month == dob.month && today.day < dob.day)) {
          age--;
        }
        umur.text = age.toString();
        print("Umur dihitung dan diset ke: \$age");
      } catch (e) {
        print("Error parsing date: \$e");
      }
    } else {
      print("userTanggalLahir kosong atau null");
    }

    if (userTinggiBadan != null && userTinggiBadan.isNotEmpty) {
      tinggiBadan.text = userTinggiBadan;
      print("Tinggi Badan diset ke: \$userTinggiBadan");
      hitungBMI();
    }
  }

  void hitungBMI() {
    final berat = double.tryParse(beratBadan.text) ?? 0;
    final tinggi = double.tryParse(tinggiBadan.text) ?? 0;

    if (berat > 0 && tinggi > 0) {
      final tinggiM = tinggi / 100;
      final hasilBmi = berat / (tinggiM * tinggiM);
      bmi.text = hasilBmi.toStringAsFixed(2);
    }
  }

  String _mapAktivitasFisik(String value) {
    final map = {
      '0': 'Jarang',
      '1': 'Sedang',
      '2': 'Sering',
    };
    return map[value] ?? value;
  }

  String _mapJenisKelamin(String value) {
    final map = {
      '0': 'Pria',
      '1': 'Wanita',
    };
    return map[value] ?? value;
  }

  String _mapYaTidak(String value) {
    final map = {
      '0': 'Tidak',
      '1': 'Ya',
    };
    return map[value] ?? value;
  }

  String _mapPolaMakan(String value) {
    final map = {
      '0': 'Sehat',
      '1': 'Tidak Sehat',
    };
    return map[value] ?? value;
  }

  Future<void> predictStroke() async {
    final apiService = Get.find<ApiService>();
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString("user_id");

    if (userId == null) {
      result.value = "❌ Gagal: user belum login";
      return;
    }

    final response = await apiService.deteksiStroke({
      "user_id": userId,
      "tekanan_darah": tekananDarah.text,
      "kolestrol": kolesterol.text,
      "gula_darah": gulaDarah.text,
      "riwayat_keluarga": _mapYaTidak(riwayatKeluarga.text),
      "merokok": _mapYaTidak(merokok.text),
      "pola_makan": _mapPolaMakan(polaMakan.text),
      "aktivitas_fisik": _mapAktivitasFisik(aktivitasFisik.text),
      "umur": umur.text,
      "jenis_kelamin": _mapJenisKelamin(jenisKelamin.text),
      "berat_badan": beratBadan.text,
      "tinggi_badan": tinggiBadan.text,
    });

    if (response['status'] == 'success') {
      result.value = response['hasil'];
    } else {
      result.value = "❌ Gagal memprediksi: ${response['message']}";
    }
  }

  @override
  void onClose() {
    tekananDarah.dispose();
    kolesterol.dispose();
    gulaDarah.dispose();
    riwayatKeluarga.dispose();
    merokok.dispose();
    polaMakan.dispose();
    aktivitasFisik.dispose();
    umur.dispose();
    jenisKelamin.dispose();
    beratBadan.dispose();
    tinggiBadan.dispose();
    bmi.dispose();
    super.onClose();
  }
}

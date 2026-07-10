import 'package:flutter/material.dart';

class DataMedisController {
  final TextEditingController tekananDarah = TextEditingController();
  final TextEditingController kolesterol = TextEditingController();
  final TextEditingController gulaDarah = TextEditingController();
  final TextEditingController riwayatKeluarga = TextEditingController();
  final TextEditingController merokok = TextEditingController();
  final TextEditingController polaMakan = TextEditingController();
  final TextEditingController aktivitasFisik = TextEditingController();
  final TextEditingController umur = TextEditingController();
  final TextEditingController jenisKelamin = TextEditingController();
  final TextEditingController beratBadan = TextEditingController();
  final TextEditingController tinggiBadan = TextEditingController();
  final TextEditingController bmi = TextEditingController();

  String hasilPrediksi = '';

  // Fungsi untuk menjalankan logika prediksi stroke
  String prediksiStroke() {
    // Untuk saat ini: dummy prediksi
    int tekanan = int.tryParse(tekananDarah.text) ?? 0;
    int kol = int.tryParse(kolesterol.text) ?? 0;
    int gula = int.tryParse(gulaDarah.text) ?? 0;
    int usia = int.tryParse(umur.text) ?? 0;

    // Dummy logic
    if (tekanan > 140 || kol > 240 || gula > 200 || usia > 60) {
      hasilPrediksi = "Hasil Prediksi: Risiko Stroke Tinggi ⚠️";
    } else {
      hasilPrediksi = "Hasil Prediksi: Risiko Stroke Rendah 🌿";
    }

    return hasilPrediksi;
  }

  void clear() {
    tekananDarah.clear();
    kolesterol.clear();
    gulaDarah.clear();
    riwayatKeluarga.clear();
    merokok.clear();
    polaMakan.clear();
    aktivitasFisik.clear();
    umur.clear();
    jenisKelamin.clear();
    beratBadan.clear();
    tinggiBadan.clear();
    bmi.clear();
    hasilPrediksi = '';
  }
}

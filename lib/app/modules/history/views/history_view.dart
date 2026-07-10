import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../controllers/history_controller.dart';

class HistoryView extends StatelessWidget {
  final controller = Get.put(HistoryController());

  HistoryView({Key? key}) : super(key: key);

  String formatTanggal(String isoDate) {
    final date = DateTime.parse(isoDate);
    final hari = DateFormat('EEEE', 'id_ID').format(date);
    final tanggal = DateFormat('d MMMM yyyy', 'id_ID').format(date);
    return '$hari, $tanggal';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.pink[50],
      body: SafeArea(
        child: Column(
          children: [
            // Header gradien
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.pink[100]!, Colors.pinkAccent.shade100],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.history, color: Colors.white, size: 32),
                      const SizedBox(width: 12),
                      const Text(
                        "Riwayat Screening Stroke",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Semua hasil deteksi dini stroke yang pernah Anda lakukan",
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            

            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: Colors.pinkAccent),
                        SizedBox(height: 16),
                        Text("Memuat riwayat..."),
                      ],
                    ),
                  );
                }

                if (controller.historyData.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.history, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          "Belum ada riwayat screening.",
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      ],
                    ),
                  );
                }

                // Grouping Data per Bulan (seperti m-banking)
                Map<String, List<dynamic>> groupedData = {};
                for (var item in controller.historyData) {
                  final dateStr = item['tanggal'];
                  String monthYear = "Tidak Diketahui";
                  if (dateStr != null) {
                    try {
                      final date = DateTime.parse(dateStr);
                      monthYear = DateFormat('MMMM yyyy', 'id_ID').format(date);
                    } catch (_) {}
                  }
                  if (!groupedData.containsKey(monthYear)) {
                    groupedData[monthYear] = [];
                  }
                  groupedData[monthYear]!.add(item);
                }

                final months = groupedData.keys.toList();

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: months.length,
                  itemBuilder: (context, index) {
                    final monthYear = months[index];
                    final items = groupedData[monthYear]!;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.pink.shade100.withOpacity(0.5),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Theme(
                        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                        child: ExpansionTile(
                          initiallyExpanded: index == 0, // Buka otomatis bulan terbaru
                          iconColor: Colors.pinkAccent,
                          collapsedIconColor: Colors.pink[800],
                          tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.pink.shade50,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.calendar_month, size: 20, color: Colors.pink[800]),
                          ),
                          title: Text(
                            monthYear,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.pink[800],
                            ),
                          ),
                          childrenPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          children: items.map((item) {
                            final input = item['input'] as Map<String, dynamic>? ?? {};
                            final hasil = item['hasil']?.toString() ?? "";
                            final isHighRisk = hasil.contains("TINGGI");
                            
                            return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.pink.shade100,
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () {
                            _showDetailDialog(item, input, hasil, isHighRisk);
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Header card: tanggal dan risk badge
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        formatTanggal(item['tanggal']),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: Colors.pinkAccent,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: isHighRisk ? Colors.red.shade50 : Colors.green.shade50,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        isHighRisk ? "⚠️ Risiko Tinggi" : "✅ Risiko Rendah",
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: isHighRisk ? Colors.red : Colors.green,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                // Ringkasan informasi penting
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    _buildSummaryChip(Icons.favorite, "${input["tekanan_darah"]} mmHg", Colors.pinkAccent),
                                    _buildSummaryChip(Icons.science, "${input["kolestrol"]}", Colors.orange),
                                    _buildSummaryChip(Icons.water_drop, "${input["gula_darah"]}", Colors.blue),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                // BMI dan hasil prediksi
                                Row(
                                  children: [
                                    _buildSummaryChip(Icons.calculate, "BMI: ${_calculateBMI(input["berat_badan"], input["tinggi_badan"])}", Colors.purple),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        hasil,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: isHighRisk ? Colors.red : Colors.green,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                // Petunjuk tap untuk detail
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Text(
                                      "Tap untuk detail",
                                      style: TextStyle(fontSize: 11, color: Colors.grey[400]),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(Icons.chevron_right, size: 16, color: Colors.grey[400]),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            );
          },
        );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: color),
          ),
        ],
      ),
    );
  }

  void _showDetailDialog(Map<String, dynamic> item, Map<String, dynamic> input, String hasil, bool isHighRisk) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Container(
          padding: const EdgeInsets.all(20),
          constraints: const BoxConstraints(maxHeight: 500),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isHighRisk ? Colors.red.shade50 : Colors.green.shade50,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(isHighRisk ? Icons.warning : Icons.check_circle, color: isHighRisk ? Colors.red : Colors.green, size: 28),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          formatTanggal(item['tanggal']),
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.pinkAccent),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          hasil,
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isHighRisk ? Colors.red : Colors.green),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildDetailRow("Tekanan Darah", "${input["tekanan_darah"]} mmHg", Icons.favorite),
                      _buildDetailRow("Kolesterol", "${input["kolestrol"]}", Icons.science),
                      _buildDetailRow("Gula Darah", "${input["gula_darah"]}", Icons.water_drop),
                      _buildDetailRow("Riwayat Keluarga", _mapYaTidakDisplay(input["riwayat_keluarga"]), Icons.family_restroom),
                      _buildDetailRow("Merokok", _mapYaTidakDisplay(input["merokok"]), Icons.smoke_free),
                      _buildDetailRow("Pola Makan", _mapPolaMakanDisplay(input["pola_makan"]), Icons.restaurant),
                      _buildDetailRow("Aktivitas Fisik", _mapAktivitasFisikDisplay(input["aktivitas_fisik"]), Icons.directions_run),
                      _buildDetailRow("Umur", "${input["umur"]} tahun", Icons.cake),
                      _buildDetailRow("Jenis Kelamin", _mapJenisKelaminDisplay(input["jenis_kelamin"]), Icons.person),
                      _buildDetailRow("Berat Badan", "${input["berat_badan"]} kg", Icons.fitness_center),
                      _buildDetailRow("Tinggi Badan", "${input["tinggi_badan"]} cm", Icons.height),
                      _buildDetailRow("BMI", _calculateBMI(input["berat_badan"], input["tinggi_badan"]), Icons.calculate),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Get.back(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pinkAccent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                child: const Text("Tutup"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.pinkAccent),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          ),
          Expanded(
            flex: 3,
            child: Text(value, style: const TextStyle(fontSize: 14)),
          ),
        ],
      ),
    );
  }

  String _mapAktivitasFisikDisplay(dynamic value) {
    if (value is String) {
      return value; // Jika sudah string, return langsung
    }
    // Jika integer, map ke string
    final map = {0: "Jarang", 1: "Sedang", 2: "Sering"};
    return map[value] ?? "-";
  }

  String _mapJenisKelaminDisplay(dynamic value) {
    if (value == 0 || value == "Pria" || value == 0.0) return "Pria";
    if (value == 1 || value == "Wanita" || value == 1.0) return "Wanita";
    return "-";
  }

  String _mapYaTidakDisplay(dynamic value) {
    if (value == 1 || value == "Ya" || value == 1.0) return "Ya";
    if (value == 0 || value == "Tidak" || value == 0.0) return "Tidak";
    return "-";
  }

  String _mapPolaMakanDisplay(dynamic value) {
    if (value == 0 || value == "Sehat" || value == 0.0) return "Sehat";
    if (value == 1 || value == "Tidak Sehat" || value == 1.0) return "Tidak Sehat";
    return "-";
  }

  String _calculateBMI(dynamic beratBadan, dynamic tinggiBadan) {
    try {
      final berat = double.parse(beratBadan.toString());
      final tinggi = double.parse(tinggiBadan.toString());
      if (berat > 0 && tinggi > 0) {
        final tinggiM = tinggi / 100;
        final bmi = berat / (tinggiM * tinggiM);
        return bmi.toStringAsFixed(2);
      }
      return "-";
    } catch (_) {
      return "-";
    }
  }

}

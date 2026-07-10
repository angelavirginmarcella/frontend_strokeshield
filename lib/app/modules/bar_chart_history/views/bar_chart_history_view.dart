import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../routes/app_pages.dart';
import '../controllers/bar_chart_history_controller.dart';

class BarChartHistoryView extends GetView<BarChartHistoryController> {
  const BarChartHistoryView({super.key});

  List<BarChartGroupData> _generateBarGroups(List<Map<String, dynamic>> data) {
    return List.generate(data.length, (index) {
      final item = data[index];
      // Ambil tekanan darah dengan aman
      double tekanan = 0;
      if (item['input'] != null && item['input']['tekanan_darah'] != null) {
        tekanan = (item['input']['tekanan_darah'] as num).toDouble();
      }
      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: tekanan,
            color: Colors.pinkAccent,
            width: 20,
            borderRadius: BorderRadius.circular(6),
          ),
        ],
      );
    });
  }

  List<String> _generateBottomLabels(List<Map<String, dynamic>> data) {
    return data.map((item) {
      final tgl = DateTime.parse(item['tanggal']);
      return DateFormat('dd/MM').format(tgl);
    }).toList();
  }

  // Hitung statistik dengan aman
  Map<String, double> _calculateStats(List<Map<String, dynamic>> data) {
    if (data.isEmpty) return {'avg': 0, 'max': 0, 'min': 0};
    List<double> values = [];
    for (var item in data) {
      double tekanan = 0;
      if (item['input'] != null && item['input']['tekanan_darah'] != null) {
        tekanan = (item['input']['tekanan_darah'] as num).toDouble();
      }
      values.add(tekanan);
    }
    double avg = values.reduce((a, b) => a + b) / values.length;
    double max = values.reduce((a, b) => a > b ? a : b);
    double min = values.reduce((a, b) => a < b ? a : b);
    return {'avg': avg, 'max': max, 'min': min};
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
                      const Icon(Icons.bar_chart, color: Colors.white, size: 32),
                      const SizedBox(width: 12),
                      const Text(
                        "Grafik Tekanan Darah",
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
                    "Pantau perkembangan tekanan darah Anda dari waktu ke waktu",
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
                final history = controller.history;
                if (history.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: Colors.pinkAccent),
                        SizedBox(height: 16),
                        Text("Memuat data..."),
                      ],
                    ),
                  );
                }

                final barGroups = _generateBarGroups(history);
                final labels = _generateBottomLabels(history);
                final stats = _calculateStats(history);
                final maxY = (stats['max']! + 10).ceilToDouble();

                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      // Kartu statistik
                      Row(
                        children: [
                          _buildStatCard("Rata-rata", "${stats['avg']!.toStringAsFixed(0)} mmHg", Icons.show_chart, Colors.blue),
                          const SizedBox(width: 12),
                          _buildStatCard("Tertinggi", "${stats['max']!.toStringAsFixed(0)} mmHg", Icons.arrow_upward, Colors.red),
                          const SizedBox(width: 12),
                          _buildStatCard("Terendah", "${stats['min']!.toStringAsFixed(0)} mmHg", Icons.arrow_downward, Colors.green),
                        ],
                      ),
                      const SizedBox(height: 24),
                      // Grafik Bar
                      Container(
                        padding: const EdgeInsets.all(16),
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Tekanan Darah (mmHg)",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              height: 280,
                              child: BarChart(
                                BarChartData(
                                  alignment: BarChartAlignment.spaceAround,
                                  maxY: maxY,
                                  barTouchData: BarTouchData(
                                    enabled: true,
                                    touchTooltipData: BarTouchTooltipData(
                                      tooltipBgColor: Colors.pinkAccent,
                                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                                        return BarTooltipItem(
                                          "${labels[group.x.toInt()]}\n${rod.toY.toStringAsFixed(0)} mmHg",
                                          const TextStyle(color: Colors.white),
                                        );
                                      },
                                    ),
                                  ),
                                  titlesData: FlTitlesData(
                                    show: true,
                                    bottomTitles: AxisTitles(
                                      sideTitles: SideTitles(
                                        showTitles: true,
                                        reservedSize: 32,
                                        getTitlesWidget: (value, meta) {
                                          if (value.toInt() >= 0 && value.toInt() < labels.length) {
                                            return Padding(
                                              padding: const EdgeInsets.only(top: 8),
                                              child: Text(
                                                labels[value.toInt()],
                                                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
                                              ),
                                            );
                                          }
                                          return const Text('');
                                        },
                                      ),
                                    ),
                                    leftTitles: AxisTitles(
                                      sideTitles: SideTitles(
                                        showTitles: true,
                                        reservedSize: 40,
                                        getTitlesWidget: (value, meta) {
                                          return Text(
                                            value.toInt().toString(),
                                            style: const TextStyle(fontSize: 11),
                                          );
                                        },
                                      ),
                                    ),
                                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                  ),
                                  gridData: FlGridData(
                                    show: true,
                                    drawVerticalLine: false,
                                    horizontalInterval: 20,
                                    getDrawingHorizontalLine: (value) {
                                      return FlLine(
                                        color: Colors.grey.shade200,
                                        strokeWidth: 1,
                                      );
                                    },
                                  ),
                                  borderData: FlBorderData(show: false),
                                  barGroups: barGroups,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Tombol Selengkapnya
                      ElevatedButton.icon(
                        onPressed: () => Get.toNamed(Routes.HISTORY),
                        icon: const Icon(Icons.history, size: 20),
                        label: const Text(
                          "Lihat Riwayat Lengkap",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.pinkAccent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          elevation: 3,
                        ),
                      ),
                      const SizedBox(height: 30),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.pink.shade100,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
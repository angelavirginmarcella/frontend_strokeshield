import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../controllers/exercise_history_controller.dart';

class ExerciseHistoryView extends GetView<ExerciseHistoryController> {
  const ExerciseHistoryView({Key? key}) : super(key: key);

  String formatTanggal(String isoDate) {
    try {
      if (!isoDate.endsWith('Z')) {
        isoDate += 'Z';
      }
      final date = DateTime.parse(isoDate).toLocal();
      return DateFormat('EEEE, dd MMMM yyyy HH:mm WIB', 'id_ID').format(date);
    } catch (e) {
      return isoDate;
    }
  }

  String _formatDuration(int seconds) {
    int minutes = seconds ~/ 60;
    int secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  List<double> _calculateDailyDurations(List<dynamic> data) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    List<double> dailyDurations = List.filled(7, 0.0);
    
    for (var item in data) {
      if (item['tanggal'] != null) {
        try {
          String dateStr = item['tanggal'];
          if (!dateStr.endsWith('Z')) dateStr += 'Z';
          final date = DateTime.parse(dateStr).toLocal();
          final itemDate = DateTime(date.year, date.month, date.day);
          
          final difference = today.difference(itemDate).inDays;
          if (difference >= 0 && difference < 7) {
            int index = 6 - difference;
            int waktu = item['waktu'] as int? ?? 0;
            dailyDurations[index] += waktu / 60.0; // Dalam menit
          }
        } catch (e) {}
      }
    }

    return dailyDurations;
  }

  List<String> _generateBottomLabels() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return List.generate(7, (index) {
      final date = today.subtract(Duration(days: 6 - index));
      return DateFormat('dd/MM').format(date); 
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.pink[50],
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.pink[200]!, Colors.pinkAccent],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
                boxShadow: [
                  BoxShadow(color: Colors.pink.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5)),
                ],
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                    onPressed: () => Get.back(),
                  ),
                  const Expanded(
                    child: Text(
                      'Aktivitas',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(width: 40), // Spacer for centering
                ],
              ),
            ),
            
            // Content
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator(color: Colors.pinkAccent));
                }

                if (controller.errorMessage.isNotEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        controller.errorMessage.value,
                        style: const TextStyle(color: Colors.red, fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                if (controller.exerciseHistoryData.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.history, size: 80, color: Colors.pink[200]),
                        const SizedBox(height: 16),
                        Text(
                          'Belum ada riwayat senam',
                          style: TextStyle(fontSize: 18, color: Colors.pink[800], fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  );
                }

                // Data untuk grafik
                final dailyDurations = _calculateDailyDurations(controller.exerciseHistoryData);
                final labels = _generateBottomLabels();
                double maxY = 10;
                for (var duration in dailyDurations) {
                  if (duration > maxY) {
                    maxY = duration + 5;
                  }
                }

                // Grouping Data per Bulan untuk detail list
                Map<String, List<dynamic>> groupedData = {};
                for (var item in controller.exerciseHistoryData) {
                  var dateStr = item['tanggal'];
                  String monthYear = "Tidak Diketahui";
                  if (dateStr != null) {
                    try {
                      if (!dateStr.endsWith('Z')) {
                        dateStr += 'Z';
                      }
                      final date = DateTime.parse(dateStr).toLocal();
                      monthYear = DateFormat('MMMM yyyy', 'id_ID').format(date);
                    } catch (_) {}
                  }
                  if (!groupedData.containsKey(monthYear)) {
                    groupedData[monthYear] = [];
                  }
                  groupedData[monthYear]!.add(item);
                }

                final months = groupedData.keys.toList();

                return SingleChildScrollView(
                  child: Column(
                    children: [
                      // Grafik Bar 1 Minggu Terakhir
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Container(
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
                                "Aktivitas 7 Hari Terakhir (Menit)",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                height: 220,
                                child: LineChart(
                                  LineChartData(
                                    minX: 0,
                                    maxX: 6,
                                    minY: 0,
                                    maxY: maxY,
                                    lineTouchData: LineTouchData(
                                      enabled: true,
                                      touchTooltipData: LineTouchTooltipData(
                                        tooltipBgColor: Colors.pinkAccent,
                                        getTooltipItems: (touchedSpots) {
                                          return touchedSpots.map((spot) {
                                            return LineTooltipItem(
                                              "${labels[spot.x.toInt()]}\n${spot.y.toStringAsFixed(1)} mnt",
                                              const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                            );
                                          }).toList();
                                        },
                                      ),
                                    ),
                                    titlesData: FlTitlesData(
                                      show: true,
                                      bottomTitles: AxisTitles(
                                        sideTitles: SideTitles(
                                          showTitles: true,
                                          reservedSize: 32,
                                          interval: 1,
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
                                      drawVerticalLine: true,
                                      horizontalInterval: maxY / 5 > 0 ? maxY / 5 : 5,
                                      getDrawingHorizontalLine: (value) {
                                        return FlLine(
                                          color: Colors.grey.shade200,
                                          strokeWidth: 1,
                                        );
                                      },
                                      getDrawingVerticalLine: (value) {
                                        return FlLine(
                                          color: Colors.grey.shade200,
                                          strokeWidth: 1,
                                        );
                                      },
                                    ),
                                    borderData: FlBorderData(
                                      show: true,
                                      border: Border(
                                        left: BorderSide(color: Colors.grey.shade300, width: 1),
                                        bottom: BorderSide(color: Colors.grey.shade300, width: 1),
                                        right: const BorderSide(color: Colors.transparent),
                                        top: const BorderSide(color: Colors.transparent),
                                      ),
                                    ),
                                    lineBarsData: [
                                      LineChartBarData(
                                        spots: List.generate(7, (index) {
                                          return FlSpot(index.toDouble(), dailyDurations[index]);
                                        }),
                                        isCurved: true,
                                        color: Colors.pinkAccent,
                                        barWidth: 3,
                                        isStrokeCapRound: true,
                                        dotData: const FlDotData(show: true),
                                        belowBarData: BarAreaData(
                                          show: true,
                                          color: Colors.pinkAccent.withOpacity(0.2),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      
                      // Detail Riwayat
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "Detail Riwayat",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.pink[800],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),

                      ListView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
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
                                  final gerakanName = item['gerakan_name'] ?? 'Tidak Diketahui';
                                  final waktu = item['waktu'] as int? ?? 0;
                                  final akurasi = (item['akurasi'] as num?)?.toDouble() ?? 0.0;
                                  final isSesuai = akurasi >= 70.0;
                                  final statusText = isSesuai ? "Gerakan Sesuai" : "Gerakan Kurang Sesuai";
                                  final statusColor = isSesuai ? Colors.green : Colors.orange;
                                  final statusBgColor = isSesuai ? Colors.green.shade50 : Colors.orange.shade50;
                                  
                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 12),
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade50,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: Colors.pink.shade100, width: 1),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                formatTanggal(item['tanggal']),
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.pink[300],
                                                ),
                                              ),
                                            ),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: statusBgColor,
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              child: Text(
                                                statusText,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                  color: statusColor,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 12),
                                        Row(
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.all(10),
                                              decoration: BoxDecoration(
                                                color: Colors.pinkAccent.withOpacity(0.1),
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              child: const Icon(Icons.directions_run, color: Colors.pinkAccent, size: 24),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    gerakanName,
                                                    style: TextStyle(
                                                      fontSize: 16,
                                                      fontWeight: FontWeight.bold,
                                                      color: Colors.grey[800],
                                                    ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Row(
                                                    children: [
                                                      const Icon(Icons.timer_outlined, size: 14, color: Colors.grey),
                                                      const SizedBox(width: 4),
                                                      Text(
                                                        "Durasi gerakan benar: ${_formatDuration(waktu)}",
                                                        style: const TextStyle(fontSize: 13, color: Colors.grey),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 24),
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
}


import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_capstoness/app/modules/user_controller.dart';
import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../controllers/home_controller.dart';

class HomeView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final userController = Get.find<UserController>();
    final homeController = Get.find<HomeController>();

    return Scaffold(
      backgroundColor: Colors.pink[50],
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Kartu selamat datang
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.pink[100]!, Colors.pinkAccent.shade100],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Obx(() => Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 8),
                              const Text("Selamat Datang 👋",
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white)),
                              const SizedBox(height: 4),
                              Text("${userController.username.value}",
                                  style: const TextStyle(
                                      fontSize: 22, color: Colors.white)),
                              const SizedBox(height: 12),
                              const Text(
                                "🌸 Mulailah hidup sehat dengan langkah kecil setiap hari!",
                                style: TextStyle(color: Colors.white70),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        GestureDetector(
                          onTap: () => Get.toNamed('/account'),
                          child: CircleAvatar(
                            radius: 22,
                            backgroundColor: Colors.white,
                            child: userController.userPhoto.value.isNotEmpty && userController.userPhoto.value.length > 500
                                ? ClipOval(child: Image.memory(base64Decode(userController.userPhoto.value), width: 44, height: 44, fit: BoxFit.cover, errorBuilder: (c,e,s) => Icon(Icons.person, size: 26, color: Colors.pink[200])))
                                : Icon(Icons.person, size: 26, color: Colors.pink[200]),
                          ),
                        ),
                      ],
                    )),
              ),

              const SizedBox(height: 30),

              // Menu Utama
              Text("Menu Utama",
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.pink[800])),
              const SizedBox(height: 16),
              GridView.count(
                shrinkWrap: true,
                crossAxisCount: 3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildMenuItem("Makanan", Icons.fastfood, '/makanan'),
                  _buildMenuItem("Screening", Icons.favorite, '/screening'),
                  _buildMenuItem("Gerakan", Icons.self_improvement, '/gerakan'),
                  _buildMenuItem("History", Icons.history, '/history'),
                  _buildMenuItem("Aktivitas", Icons.directions_run, '/exercise-history'),
                  _buildMenuItem("Info", Icons.info_outline, '/info-webview'),
                ],
              ),
              const SizedBox(height: 30),

              // ========== TREN KESEHATAN ANDA (GRAFIK) ==========
              _buildTrendsDashboard(homeController),
              const SizedBox(height: 30),

              // ========== BAGIAN INFO PENTING STROKE ==========
              Text("Info Penting Stroke",
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.pink[800])),
              const SizedBox(height: 16),

              // 1. Pengertian Stroke
              _buildInfoCard(
                title: "🧠 Apa itu Stroke?",
                content:
                    "Stroke adalah kondisi medis darurat yang terjadi ketika aliran darah ke bagian otak terhambat (stroke iskemik) atau terjadi pecahnya pembuluh darah di otak (stroke hemoragik). Akibatnya, sel-sel otak kekurangan oksigen dan mulai mati dalam hitungan menit. Gejala yang muncul tergantung pada area otak yang terkena.",
                icon: Icons.health_and_safety,
              ),

              const SizedBox(height: 16),

              // 2. FAST Stroke
              _buildFastCard(),

              const SizedBox(height: 16),

              // 3. Pencegahan Stroke
              _buildArticleCard(
                title: '🧠 Pencegahan Stroke',
                content:
                    'Terapkan gaya hidup sehat: konsumsi sayur & buah, cukup tidur, dan hindari stres berlebihan. Stroke bisa dicegah sejak dini.',
              ),

              const SizedBox(height: 16),

              // 4. Gaya Hidup Sehat
              _buildArticleCard(
                title: '💡 Gaya Hidup Sehat',
                content:
                    'Dengan aktivitas rutin dan pola makan bergizi, tubuh lebih kuat dan risiko penyakit berkurang. Mulai dari langkah kecil hari ini!',
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  // Menu item builder
  Widget _buildMenuItem(String label, IconData icon, String? route) {
    return GestureDetector(
      onTap: () {
        if (route != null) {
          Get.toNamed(route);
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.pink.shade100, blurRadius: 6)],
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 36, color: Colors.pink),
            const SizedBox(height: 8),
            Expanded(
              child: Center(
                child: Text(
                  label,
                  style: TextStyle(
                      color: Colors.pink[800], 
                      fontWeight: FontWeight.bold,
                      fontSize: 13),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Artikel edukasi biasa (untuk pencegahan dan gaya hidup)
  Widget _buildArticleCard({required String title, required String content}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.pink.shade100, blurRadius: 6)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.pink[800])),
          const SizedBox(height: 10),
          Text(content, style: TextStyle(fontSize: 14, color: Colors.grey[800])),
        ],
      ),
    );
  }

  // Card info umum (untuk pengertian stroke)
  Widget _buildInfoCard({
    required String title,
    required String content,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.pink.shade100, blurRadius: 6)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.pinkAccent, size: 24),
              const SizedBox(width: 8),
              Expanded(
                child: Text(title,
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.pink[800])),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(content, style: TextStyle(fontSize: 14, color: Colors.grey[800])),
        ],
      ),
    );
  }

  // Card khusus FAST Stroke
  Widget _buildFastCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.pink.shade100, Colors.pinkAccent.shade100],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.pinkAccent.withOpacity(0.3)),
        boxShadow: [BoxShadow(color: Colors.pink.shade100, blurRadius: 6)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.white, size: 24),
              const SizedBox(width: 8),
              Expanded(
                child: Text("Kenali Gejala Stroke dengan FAST",
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildFastItem("Face (Wajah)", "Wajah tidak simetris, sebelah terkulai", Colors.white),
          const SizedBox(height: 8),
          _buildFastItem("Arm (Lengan)", "Lengan sebelah terasa lemah atau mati rasa", Colors.white),
          const SizedBox(height: 8),
          _buildFastItem("Speech (Bicara)", "Bicara pelo, tidak jelas, atau tidak bisa bicara", Colors.white),
          const SizedBox(height: 8),
          _buildFastItem("Time (Waktu)", "Segera hubungi 118/119 atau ke rumah sakit terdekat!", Colors.white),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.3),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              "⚠️ Setiap menit sangat berharga! Jangan menunggu gejala membaik.",
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFastItem(String title, String description, Color textColor) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 6),
          width: 6,
          height: 6,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: TextStyle(fontSize: 14, color: textColor),
              children: [
                TextSpan(
                  text: "$title: ",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(text: description),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // Dashboard Visualisasi Tren Kesehatan
  Widget _buildTrendsDashboard(HomeController controller) {
    final metrics = [
      {'key': 'tekanan_darah', 'label': 'Tekanan Darah', 'icon': Icons.favorite, 'color': Colors.pink, 'unit': 'mmHg'},
      {'key': 'kolestrol', 'label': 'Kolesterol', 'icon': Icons.science, 'color': Colors.orange, 'unit': 'mg/dL'},
      {'key': 'gula_darah', 'label': 'Gula Darah', 'icon': Icons.water_drop, 'color': Colors.blue, 'unit': 'mg/dL'},
      {'key': 'berat_badan', 'label': 'Berat Badan', 'icon': Icons.fitness_center, 'color': Colors.purple, 'unit': 'kg'},
      {'key': 'bmi', 'label': 'BMI', 'icon': Icons.calculate, 'color': Colors.teal, 'unit': ''},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Judul section
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Tren Kesehatan Anda 📈",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.pink[800],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Pantau perkembangan screening kesehatan Anda",
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.pink[400],
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(Icons.refresh, color: Colors.pink[800]),
              onPressed: () => controller.fetchHistory(),
              tooltip: "Perbarui Data",
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Horizontal pill selector untuk metrik
        SizedBox(
          height: 42,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: metrics.length,
            itemBuilder: (context, index) {
              final metric = metrics[index];
              final key = metric['key'] as String;
              final label = metric['label'] as String;
              final icon = metric['icon'] as IconData;
              final color = metric['color'] as Color;

              return Obx(() {
                final isActive = controller.activeMetric.value == key;
                return GestureDetector(
                  onTap: () => controller.activeMetric.value = key,
                  child: Container(
                    margin: const EdgeInsets.only(right: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: isActive
                          ? LinearGradient(
                              colors: [color, color.withOpacity(0.8)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : null,
                      color: isActive ? null : Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: isActive ? color.withOpacity(0.3) : Colors.pink.shade50.withOpacity(0.5),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                      border: isActive
                          ? null
                          : Border.all(color: Colors.pink.shade100.withOpacity(0.5)),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          icon,
                          size: 18,
                          color: isActive ? Colors.white : color,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: isActive ? Colors.white : Colors.pink[800],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              });
            },
          ),
        ),
        const SizedBox(height: 20),

        // Tampilan Grafik atau Placeholder
        Obx(() {
          if (controller.isLoading.value) {
            return Container(
              height: 220,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: Colors.pink.shade50, blurRadius: 8),
                ],
              ),
              child: const Center(
                child: CircularProgressIndicator(color: Colors.pinkAccent),
              ),
            );
          }

          final selectedKey = controller.activeMetric.value;
          final currentMeta = metrics.firstWhere((m) => m['key'] == selectedKey);
          final activeColor = currentMeta['color'] as Color;
          final activeUnit = currentMeta['unit'] as String;

          final spots = controller.getChartSpots(selectedKey);

          // Kondisi 1: Tidak ada data sama sekali
          if (spots.isEmpty) {
            return _buildEmptyHistoryPlaceholder();
          }

          // Kondisi 2: Hanya ada 1 data (tidak bisa digambar garis tren)
          if (spots.length == 1) {
            final spotValue = spots.first.y;
            final spotDate = controller.getBottomLabel(spots.first.x);
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.pink.shade100.withOpacity(0.5),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Icon(currentMeta['icon'] as IconData, size: 48, color: activeColor),
                  const SizedBox(height: 12),
                  Text(
                    "Hasil Screening Pertama Anda",
                    style: TextStyle(fontSize: 14, color: Colors.grey[600], fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "$spotValue $activeUnit",
                    style: TextStyle(fontSize: 32, color: activeColor, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Tanggal: $spotDate",
                    style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.pink.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.info_outline, size: 16, color: Colors.pink[800]),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            "Lakukan screening sekali lagi untuk memplot grafik tren perkembangan kesehatan Anda!",
                            style: TextStyle(fontSize: 11, color: Colors.pink[800], fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }

          // Kondisi 3: Ada 2 data atau lebih (Tampilkan grafik premium)
          final stats = controller.getStats(selectedKey);
          final values = spots.map((s) => s.y).toList();
          final maxVal = values.reduce((a, b) => a > b ? a : b);
          final minVal = values.reduce((a, b) => a < b ? a : b);
          final yPadding = (maxVal - minVal) * 0.15 > 0 ? (maxVal - minVal) * 0.15 : 5.0;
          
          final double minY = (minVal - yPadding >= 0) ? (minVal - yPadding) : 0;
          final double maxY = maxVal + yPadding;

          return Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.pink.shade100.withOpacity(0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Kartu Statistik Cepat
                Row(
                  children: [
                    _buildStatMetricCard("Rata-rata", "${stats['avg']!.toStringAsFixed(1)}", activeColor),
                    const SizedBox(width: 8),
                    _buildStatMetricCard("Tertinggi", "${stats['max']!.toStringAsFixed(1)}", Colors.redAccent),
                    const SizedBox(width: 8),
                    _buildStatMetricCard("Terendah", "${stats['min']!.toStringAsFixed(1)}", Colors.green),
                  ],
                ),
                const SizedBox(height: 24),
                
                // Grafik LineChart
                SizedBox(
                  height: 200,
                  child: LineChart(
                    LineChartData(
                      minY: minY,
                      maxY: maxY,
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        getDrawingHorizontalLine: (value) {
                          return FlLine(
                            color: Colors.grey[100]!,
                            strokeWidth: 1,
                          );
                        },
                      ),
                      titlesData: FlTitlesData(
                        show: true,
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 28,
                            getTitlesWidget: (value, meta) {
                              final label = controller.getBottomLabel(value);
                              return SideTitleWidget(
                                axisSide: meta.axisSide,
                                child: Text(
                                  label,
                                  style: TextStyle(color: Colors.grey[500], fontSize: 9, fontWeight: FontWeight.bold),
                                ),
                              );
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 36,
                            getTitlesWidget: (value, meta) {
                              return SideTitleWidget(
                                axisSide: meta.axisSide,
                                child: Text(
                                  value.toStringAsFixed(0),
                                  style: TextStyle(color: Colors.grey[500], fontSize: 9),
                                ),
                              );
                            },
                          ),
                        ),
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      ),
                      borderData: FlBorderData(show: false),
                      lineTouchData: LineTouchData(
                        touchTooltipData: LineTouchTooltipData(
                          tooltipBgColor: activeColor.withOpacity(0.95),
                          getTooltipItems: (touchedSpots) {
                            return touchedSpots.map((spot) {
                              final label = controller.getBottomLabel(spot.x);
                              return LineTooltipItem(
                                "$label\n${spot.y} $activeUnit",
                                const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                              );
                            }).toList();
                          },
                        ),
                      ),
                      lineBarsData: [
                        LineChartBarData(
                          spots: spots,
                          isCurved: true,
                          color: activeColor,
                          barWidth: 4,
                          isStrokeCapRound: true,
                          dotData: FlDotData(
                            show: true,
                            getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                              radius: 4.5,
                              color: Colors.white,
                              strokeWidth: 3,
                              strokeColor: activeColor,
                            ),
                          ),
                          belowBarData: BarAreaData(
                            show: true,
                            gradient: LinearGradient(
                              colors: [
                                activeColor.withOpacity(0.35),
                                activeColor.withOpacity(0.01),
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  // Card Statistik Metric Helper
  Widget _buildStatMetricCard(String title, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.12), width: 1),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Placeholder ketika riwayat kosong
  Widget _buildEmptyHistoryPlaceholder() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.pink.shade100.withOpacity(0.5),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.pink[50],
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.insights_outlined, size: 44, color: Colors.pink[300]),
          ),
          const SizedBox(height: 14),
          const Text(
            "Belum Ada Data Grafik",
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          const SizedBox(height: 6),
          Text(
            "Lakukan screening kesehatan pertamamu untuk melacak perkembangan kesehatanmu secara teratur di sini!",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: Colors.grey[600]),
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: () => Get.toNamed('/screening'),
            icon: const Icon(Icons.favorite, size: 16),
            label: const Text("Mulai Screening Dini 🌸"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.pinkAccent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              elevation: 2,
            ),
          ),
        ],
      ),
    );
  }
}
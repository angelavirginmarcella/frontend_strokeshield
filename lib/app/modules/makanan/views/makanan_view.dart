import 'package:flutter/material.dart';
import 'package:flutter_capstoness/app/modules/home/controllers/home_controller.dart';
import 'package:flutter_capstoness/app/routes/app_pages.dart';
import 'package:get/get.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class MakananView extends GetView<HomeController> {
  const MakananView({Key? key}) : super(key: key);

  final List<String> titles = const ["Makanan Sehat", "Pantangan", "Menu Harian"];
  final List<IconData> icons = const [
    FontAwesomeIcons.appleAlt,
    FontAwesomeIcons.ban,
    FontAwesomeIcons.utensils,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.pink[50],
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header dengan ilustrasi
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.pink[100]!, Colors.pinkAccent.shade100],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.restaurant_menu, color: Colors.white, size: 40),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "🍽️ Ayo Cek Disini!",
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Temukan informasi penting tentang pola makan sehat",
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Tab Navigator yang lebih menarik
              Obx(() {
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.pink.shade100,
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(titles.length, (index) {
                        bool isSelected = controller.selectedIndex.value == index;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () {
                              controller.changeTab(index);
                              if (index == 0) {
                                Get.toNamed(Routes.HEALTHY_FOOD);
                              } else if (index == 1) {
                                Get.toNamed(Routes.UNHEALTHY_FOOD);
                              } else if (index == 2) {
                                Get.toNamed('/daily-menu');
                              }
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: isSelected ? Colors.pinkAccent : Colors.transparent,
                                borderRadius: BorderRadius.circular(28),
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    icons[index],
                                    color: isSelected ? Colors.white : Colors.pinkAccent,
                                    size: 24,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    titles[index],
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: isSelected ? Colors.white : Colors.pinkAccent,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                );
              }),

              const SizedBox(height: 30),

              // Quote card dengan desain lebih menarik
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.pink.shade50, Colors.white],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.pinkAccent.withOpacity(0.3)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.pink.shade100,
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.pinkAccent.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.format_quote, color: Colors.pinkAccent, size: 28),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        "\"Mencegah lebih baik daripada mengobati. Mulailah dari piring makanmu hari ini.\"",
                        style: const TextStyle(
                          fontSize: 14,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // Section Tips Sehat Hari Ini
              _buildSectionHeader(Icons.health_and_safety, "Tips Sehat Hari Ini"),
              const SizedBox(height: 12),
              ..._buildTips(),

              const SizedBox(height: 30),

              // Section Fakta Menarik
              _buildSectionHeader(Icons.lightbulb_outline, "Fakta Menarik"),
              const SizedBox(height: 12),
              ..._buildFacts(),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(IconData icon, String title) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.pinkAccent.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Colors.pinkAccent, size: 22),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.pink,
          ),
        ),
      ],
    );
  }

  List<Widget> _buildTips() {
    final tips = [
      {"icon": Icons.water_drop, "text": "Minum air putih minimal 8 gelas sehari."},
      {"icon": Icons.ramen_dining, "text": "Batasi konsumsi garam maksimal 1 sendok teh per hari."},
      {"icon": Icons.directions_run, "text": "Rutin olahraga minimal 30 menit setiap hari."},
      {"icon": Icons.bedtime, "text": "Tidur cukup minimal 7 jam per malam."},
      {"icon": Icons.agriculture, "text": "Perbanyak makan sayur dan buah lokal."},
    ];

    return tips.map((tip) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.pink.shade50,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(tip["icon"] as IconData, color: Colors.green, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                tip["text"] as String,
                style: const TextStyle(fontSize: 14, color: Colors.black87),
              ),
            ),
          ],
        ),
      );
    }).toList();
  }

  List<Widget> _buildFacts() {
    final facts = [
      {
        "icon": FontAwesomeIcons.heartbeat,
        "text": "Tahukah kamu? Makan pisang tiap hari bisa menurunkan tekanan darah.",
        "color": Colors.redAccent,
      },
      {
        "icon": FontAwesomeIcons.bowlFood,
        "text": "Oatmeal membantu menurunkan kolesterol karena tinggi serat larut.",
        "color": Colors.orange,
      },
      {
        "icon": FontAwesomeIcons.fish,
        "text": "Ikan kembung lokal punya omega-3 setara salmon!",
        "color": Colors.blueAccent,
      },
    ];

    return facts.map((fact) {
      return Container(
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, Colors.pink.shade50],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.pink.shade100,
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
          border: Border.all(color: Colors.pinkAccent.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: (fact["color"] as Color).withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(fact["icon"] as IconData, color: fact["color"] as Color, size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                fact["text"] as String,
                style: const TextStyle(fontSize: 14, height: 1.4, color: Colors.black87),
              ),
            ),
          ],
        ),
      );
    }).toList();
  }
}
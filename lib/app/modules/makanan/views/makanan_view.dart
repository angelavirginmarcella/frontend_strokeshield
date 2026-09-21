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
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Text(
                "Pola Makan Sehat",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: Colors.pink.shade800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Temukan informasi penting tentang pola makan sehat dan rekomendasi menu harianmu.",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 32),

              // Tab Navigator - Minimalist
              Obx(() {
                return Container(
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: Colors.grey.shade200, width: 1),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: isSelected ? Colors.pinkAccent : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  icons[index],
                                  color: isSelected ? Colors.pinkAccent : Colors.grey.shade400,
                                  size: 20,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  titles[index],
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                    color: isSelected ? Colors.pinkAccent : Colors.grey.shade500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                );
              }),

              const SizedBox(height: 32),

              // Quote - Simple typography
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.format_quote_rounded, color: Colors.pinkAccent.shade100, size: 40),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "Mencegah lebih baik daripada mengobati. Mulailah dari piring makanmu hari ini.",
                      style: TextStyle(
                        fontSize: 16,
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey.shade800,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 40),

              // Section Tips Sehat Hari Ini
              _buildSectionHeader(Icons.health_and_safety_outlined, "Tips Sehat Hari Ini"),
              const SizedBox(height: 16),
              ..._buildTips(),

              const SizedBox(height: 40),

              // Section Fakta Menarik
              _buildSectionHeader(Icons.lightbulb_outline, "Fakta Menarik"),
              const SizedBox(height: 16),
              ..._buildFacts(),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: Colors.pinkAccent, size: 24),
        const SizedBox(width: 12),
        Text(
          title,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade900,
          ),
        ),
      ],
    );
  }

  List<Widget> _buildTips() {
    final tips = [
      {"icon": Icons.water_drop_outlined, "text": "Minum air putih minimal 8 gelas sehari."},
      {"icon": Icons.ramen_dining_outlined, "text": "Batasi konsumsi garam maksimal 1 sendok teh per hari."},
      {"icon": Icons.directions_run_outlined, "text": "Rutin olahraga minimal 30 menit setiap hari."},
      {"icon": Icons.bedtime_outlined, "text": "Tidur cukup minimal 7 jam per malam."},
      {"icon": Icons.agriculture_outlined, "text": "Perbanyak makan sayur dan buah lokal."},
    ];

    return tips.map((tip) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 20.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(tip["icon"] as IconData, color: Colors.green.shade600, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 6.0),
                child: Text(
                  tip["text"] as String,
                  style: TextStyle(fontSize: 15, color: Colors.grey.shade800, height: 1.4),
                ),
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
        "text": "Makan pisang tiap hari bisa menurunkan tekanan darah.",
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
      return Padding(
        padding: const EdgeInsets.only(bottom: 24.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: (fact["color"] as Color).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(fact["icon"] as IconData, color: fact["color"] as Color, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  fact["text"] as String,
                  style: TextStyle(fontSize: 15, color: Colors.grey.shade800, height: 1.4),
                ),
              ),
            ),
          ],
        ),
      );
    }).toList();
  }
}
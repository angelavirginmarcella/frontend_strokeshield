import 'package:flutter/material.dart';

class UnhealthyFoodView extends StatelessWidget {
  const UnhealthyFoodView({super.key});

  final List<Map<String, dynamic>> restrictedFoods = const [
    {
      "name": "Makanan Cepat Saji",
      "category": "Tinggi Lemak Trans",
      "risk": "Meningkatkan kolesterol jahat dan risiko penyakit jantung.",
      "icon": Icons.fastfood_outlined,
      "medicalInfo":
          "Lemak trans dan sodium tinggi pada fast food dapat menyumbat pembuluh darah, meningkatkan tekanan darah, dan memperparah risiko stroke.",
      "tips":
          "Ganti dengan makanan rumahan seperti ayam kukus, nasi merah, dan sayur rebus tanpa santan.",
    },
    {
      "name": "Keripik Kemasan",
      "category": "Tinggi Garam",
      "risk": "Menyebabkan tekanan darah tinggi.",
      "icon": Icons.local_mall_outlined,
      "medicalInfo":
          "Keripik mengandung sodium tinggi yang memperburuk tekanan darah, salah satu pemicu utama stroke.",
      "tips":
          "Ganti dengan kacang rebus tanpa garam, edamame, atau buah-buahan segar.",
    },
    {
      "name": "Daging Olahan",
      "category": "Sosis, Nugget, dll.",
      "risk": "Mengandung natrium nitrat dan pengawet berisiko.",
      "icon": Icons.lunch_dining_outlined,
      "medicalInfo":
          "Pengawet seperti nitrat dalam daging olahan dapat merusak pembuluh darah dan meningkatkan risiko hipertensi.",
      "tips":
          "Pilih protein tanpa pengawet seperti ikan kukus, dada ayam tanpa kulit, atau tempe rebus.",
    },
    {
      "name": "Minuman Bersoda",
      "category": "Tinggi Gula",
      "risk": "Meningkatkan risiko diabetes dan obesitas.",
      "icon": Icons.local_drink_outlined,
      "medicalInfo":
          "Gula tinggi memicu resistensi insulin, obesitas, dan gangguan metabolik yang memperbesar risiko stroke.",
      "tips":
          "Ganti dengan infused water, teh herbal tanpa gula, atau jus buah asli tanpa tambahan gula.",
    },
    {
      "name": "Makanan Kalengan",
      "category": "Tinggi Natrium",
      "risk": "Meningkatkan tekanan darah dan beban jantung.",
      "icon": Icons.inventory_2_outlined,
      "medicalInfo":
          "Makanan kaleng mengandung sodium dan pengawet tinggi yang dapat menyebabkan ketidakseimbangan cairan dan tekanan darah meningkat.",
      "tips":
          "Ganti dengan sayur segar, buah-buahan, atau olahan rumah yang bebas pengawet.",
    },
    {
      "name": "Gorengan",
      "category": "Lemak Trans & Minyak Jelantah",
      "risk": "Meningkatkan kadar kolesterol jahat (LDL).",
      "icon": Icons.set_meal_outlined,
      "medicalInfo":
          "Minyak goreng berulang kali dapat memicu radikal bebas dan meningkatkan kolesterol jahat, memperburuk risiko stroke.",
      "tips":
          "Pilih metode memasak seperti kukus, rebus, atau panggang. Ganti dengan tahu/tempe kukus.",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.grey.shade800),
        title: Text(
          "Pantangan Makanan",
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: Colors.grey.shade900,
            letterSpacing: -0.3,
          ),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 20),
        itemCount: restrictedFoods.length,
        separatorBuilder: (context, index) => Divider(
          color: Colors.grey.shade200,
          thickness: 1,
          height: 48,
        ),
        itemBuilder: (context, index) {
          final food = restrictedFoods[index];
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      food['icon'] as IconData,
                      color: Colors.pinkAccent,
                      size: 28,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            food['name'] as String,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.shade900,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "${food['category']} • ${food['risk']}",
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _buildInfoSection(
                  icon: Icons.info_outline,
                  text: food['medicalInfo'] as String,
                  iconColor: Colors.redAccent.shade400,
                ),
                const SizedBox(height: 16),
                _buildInfoSection(
                  icon: Icons.check_circle_outline,
                  text: food['tips'] as String,
                  iconColor: Colors.green.shade600,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoSection({
    required IconData icon,
    required String text,
    required Color iconColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2.0),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 14.5,
              color: Colors.grey.shade800,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';

class UnhealthyFoodView extends StatelessWidget {
  const UnhealthyFoodView({super.key});

  final List<Map<String, dynamic>> restrictedFoods = const [
    {
      "name": "Makanan Cepat Saji",
      "category": "Tinggi Lemak Trans",
      "risk": "Meningkatkan kolesterol jahat dan risiko penyakit jantung.",
      "icon": Icons.fastfood,
      "medicalInfo":
          "Lemak trans dan sodium tinggi pada fast food dapat menyumbat pembuluh darah, meningkatkan tekanan darah, dan memperparah risiko stroke.",
      "tips":
          "Ganti dengan makanan rumahan seperti ayam kukus, nasi merah, dan sayur rebus tanpa santan.",
    },
    {
      "name": "Keripik Kemasan",
      "category": "Tinggi Garam",
      "risk": "Menyebabkan tekanan darah tinggi.",
      "icon": Icons.local_mall,
      "medicalInfo":
          "Keripik mengandung sodium tinggi yang memperburuk tekanan darah, salah satu pemicu utama stroke.",
      "tips":
          "Ganti dengan kacang rebus tanpa garam, edamame, atau buah-buahan segar.",
    },
    {
      "name": "Daging Olahan",
      "category": "Sosis, Nugget, dll.",
      "risk": "Mengandung natrium nitrat dan pengawet berisiko.",
      "icon": Icons.lunch_dining,
      "medicalInfo":
          "Pengawet seperti nitrat dalam daging olahan dapat merusak pembuluh darah dan meningkatkan risiko hipertensi.",
      "tips":
          "Pilih protein tanpa pengawet seperti ikan kukus, dada ayam tanpa kulit, atau tempe rebus.",
    },
    {
      "name": "Minuman Bersoda",
      "category": "Tinggi Gula",
      "risk": "Meningkatkan risiko diabetes dan obesitas.",
      "icon": Icons.local_drink,
      "medicalInfo":
          "Gula tinggi memicu resistensi insulin, obesitas, dan gangguan metabolik yang memperbesar risiko stroke.",
      "tips":
          "Ganti dengan infused water, teh herbal tanpa gula, atau jus buah asli tanpa tambahan gula.",
    },
    {
      "name": "Makanan Kalengan",
      "category": "Tinggi Natrium",
      "risk": "Meningkatkan tekanan darah dan beban jantung.",
      "icon": Icons.local_drink,
      "medicalInfo":
          "Makanan kaleng mengandung sodium dan pengawet tinggi yang dapat menyebabkan ketidakseimbangan cairan dan tekanan darah meningkat.",
      "tips":
          "Ganti dengan sayur segar, buah-buahan, atau olahan rumah yang bebas pengawet.",
    },
    {
      "name": "Gorengan",
      "category": "Lemak Trans & Minyak Jelantah",
      "risk": "Meningkatkan kadar kolesterol jahat (LDL).",
      "icon": Icons.set_meal,
      "medicalInfo":
          "Minyak goreng berulang kali dapat memicu radikal bebas dan meningkatkan kolesterol jahat, memperburuk risiko stroke.",
      "tips":
          "Pilih metode memasak seperti kukus, rebus, atau panggang. Ganti dengan tahu/tempe kukus.",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCEFF3),
      appBar: AppBar(
        backgroundColor: Colors.pinkAccent,
        elevation: 2,
        centerTitle: true,
        title: const Text(
          "Pantangan Makanan untuk Stroke",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: ListView.builder(
        itemCount: restrictedFoods.length,
        itemBuilder: (context, index) {
          final food = restrictedFoods[index];
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.pink.shade100.withOpacity(0.3),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: Colors.pink.shade100,
                          child: Icon(food['icon'], color: Colors.pinkAccent),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            food['name'],
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(Icons.warning_amber_rounded,
                            color: Colors.orange, size: 18),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            "${food['category']} • ${food['risk']}",
                            style: const TextStyle(fontSize: 13.5),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildInfoCard(
                      icon: Icons.info_outline,
                      text: food['medicalInfo'],
                      backgroundColor: Colors.red.shade50,
                    ),
                    const SizedBox(height: 10),
                    _buildInfoCard(
                      icon: Icons.check_circle_outline,
                      text: food['tips'],
                      backgroundColor: Colors.green.shade50,
                      iconColor: Colors.green,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String text,
    required Color backgroundColor,
    Color iconColor = Colors.redAccent,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 13.5),
            ),
          ),
        ],
      ),
    );
  }
}

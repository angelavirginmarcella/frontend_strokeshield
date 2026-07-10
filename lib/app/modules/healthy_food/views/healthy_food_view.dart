import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HealthyFoodView extends StatelessWidget {
  const HealthyFoodView({super.key});

  final List<Map<String, dynamic>> foods = const [
    {
      "name": "Ikan Kembung",
      "category": "Ikan Laut",
      "benefit": "Mengandung omega-3 tinggi untuk menurunkan kolesterol.",
      "icon": Icons.set_meal,
    },
    {
      "name": "Tempe",
      "category": "Protein Nabati",
      "benefit": "Kaya isoflavon, membantu menurunkan kolesterol jahat.",
      "icon": Icons.rice_bowl,
    },
    {
      "name": "Tahu",
      "category": "Protein Nabati",
      "benefit": "Mengandung lemak sehat dan rendah kolesterol.",
      "icon": Icons.restaurant,
    },
    {
      "name": "Sayur Bayam",
      "category": "Sayuran Hijau",
      "benefit": "Mengandung lutein dan serat yang baik untuk jantung.",
      "icon": Icons.eco,
    },
    {
      "name": "Buah Alpukat",
      "category": "Buah Lemak Sehat",
      "benefit": "Lemak tak jenuh tunggal yang bantu turunkan LDL.",
      "icon": Icons.nature_people,
    },
    {
      "name": "Oatmeal",
      "category": "Serat Larut",
      "benefit": "Mengurangi penyerapan kolesterol di usus.",
      "icon": Icons.ramen_dining,
    },
    {
      "name": "Kacang Tanah Rebus",
      "category": "Kacang-kacangan",
      "benefit": "Sumber lemak baik dan serat yang tinggi.",
      "icon": Icons.grass,
    },
    {
      "name": "Minyak Kelapa Murni (VCO)",
      "category": "Minyak Sehat",
      "benefit": "Dalam jumlah wajar bisa membantu metabolisme lemak.",
      "icon": Icons.oil_barrel,
    },
    {
      "name": "Kacang Almond",
      "category": "Kacang-kacangan",
      "benefit": "Mengandung lemak sehat dan vitamin E yang baik untuk jantung.",
      "icon": Icons.energy_savings_leaf,
    },
    {
      "name": "Pisang",
      "category": "Buah",
      "benefit": "Sumber kalium untuk menjaga tekanan darah tetap stabil.",
      "icon": Icons.local_grocery_store,
    },
    {
      "name": "Teh Hijau",
      "category": "Minuman Sehat",
      "benefit": "Kaya antioksidan, bantu melancarkan sirkulasi darah.",
      "icon": Icons.local_cafe,
    },
    {
      "name": "Tomat",
      "category": "Sayuran Merah",
      "benefit": "Mengandung likopen dan antioksidan, cegah pembekuan darah.",
      "icon": Icons.local_florist,
    },
    {
      "name": "Minyak Zaitun",
      "category": "Minyak Sehat",
      "benefit": "Menurunkan inflamasi dan kolesterol jahat.",
      "icon": Icons.oil_barrel,
    },
    {
      "name": "Jeruk",
      "category": "Buah Citrus",
      "benefit": "Kaya vitamin C dan flavonoid, bantu kesehatan pembuluh darah.",
      "icon": Icons.local_grocery_store,
    },
    {
      "name": "Brokoli",
      "category": "Sayuran Hijau",
      "benefit": "Kaya serat & antioksidan, bantu detoksifikasi tubuh.",
      "icon": Icons.grass,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.pink[50],
      appBar: AppBar(
        title: const Text(
          "Makanan Sehat Penurun Kolesterol",
          style: TextStyle(fontSize: 18),
        ),
        backgroundColor: Colors.pinkAccent,
        centerTitle: true,
        elevation: 2,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        itemCount: foods.length,
        itemBuilder: (context, index) {
          final food = foods[index];
          return Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            elevation: 3,
            margin: const EdgeInsets.symmetric(vertical: 8),
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    food['icon'],
                    color: Colors.pinkAccent,
                    size: 32,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          food['name'],
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          food['category'],
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          food['benefit'],
                          style: const TextStyle(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

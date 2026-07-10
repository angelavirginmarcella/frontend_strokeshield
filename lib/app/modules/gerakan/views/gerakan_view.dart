import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_capstoness/app/routes/app_pages.dart';

class GerakanView extends StatelessWidget {
  final List<Map<String, String>> gerakanList = [
    {
      "judul": "Adu sisi kelingking",
      "deskripsi":
          "Melatih koordinasi motorik halus dan memperkuat otot jari serta stimulasi saraf sensorik.",
      "icon": "✋"
    },
    {
      "judul": "Adu sisi telunjuk",
      "deskripsi":
          "Meningkatkan ketepatan gerakan jari, menjaga respons saraf, dan melatih konsentrasi.",
      "icon": "👉"
    },
    {
      "judul": "Menekan jari-jari",
      "deskripsi":
          "Memperkuat otot tangan, menjaga kemampuan menggenggam, dan melancarkan peredaran darah.",
      "icon": "👌"
    },
    {
      "judul": "Menekan pergelangan",
      "deskripsi":
          "Menguatkan sendi dan otot pergelangan serta melatih fleksibilitas tangan.",
      "icon": "🤚"
    },
    {
      "judul": "Menepuk jari",
      "deskripsi":
          "Menstimulasi saraf ujung jari dan menjaga kepekaan sensorik tangan.",
      "icon": "🖐️"
    },
    {
      "judul": "Menepuk paha",
      "deskripsi":
          "Meningkatkan sirkulasi darah di paha dan melatih kepekaan tubuh bagian bawah.",
      "icon": "🦵"
    },
    {
      "judul": "Menepuk perut",
      "deskripsi":
          "Melatih kesadaran tubuh, memperkuat otot inti, dan merangsang sistem pencernaan.",
      "icon": "🤰"
    },
    {
      "judul": "Menepuk pinggang",
      "deskripsi":
          "Menjaga kelenturan tubuh bagian tengah dan mencegah kekakuan otot pinggang.",
      "icon": "🧘"
    },
    {
      "judul": "Menepuk punggung tangan",
      "deskripsi":
          "Melancarkan aliran darah dan menjaga kepekaan saraf tangan.",
      "icon": "🤲"
    },
    {
      "judul": "Menepuk samping betis",
      "deskripsi":
          "Merangsang otot betis dan memperbaiki sirkulasi darah ke kaki.",
      "icon": "🦶"
    },
    {
      "judul": "Menepuk sela jari-jari",
      "deskripsi":
          "Merangsang saraf sensorik dan menjaga elastisitas kulit tangan.",
      "icon": "🖖"
    },
    {
      "judul": "Mengetuk lengan dan bahu",
      "deskripsi":
          "Melemaskan otot yang tegang dan melancarkan aliran darah tubuh bagian atas.",
      "icon": "💪"
    },
    {
      "judul": "Silang ibu jari",
      "deskripsi":
          "Meningkatkan konsentrasi, koordinasi bilateral, dan kerja otak kanan dan kiri.",
      "icon": "👍"
    },
    {
      "judul": "Tepuk tangan",
      "deskripsi":
          "Meningkatkan kesadaran gerak, sirkulasi darah, dan memberi efek relaksasi.",
      "icon": "👏"
    },
  ];

  // Menampilkan dialog pilihan risiko sebelum memulai senam
  void _showRiskSelectionDialog() {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Pilih Tingkat Risiko Stroke Anda',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Text(
                'Sesuaikan dengan hasil screening Anda',
                style: TextStyle(fontSize: 13, color: Colors.grey),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildRiskOption(
                    label: 'Rendah',
                    icon: Icons.health_and_safety,
                    color: Colors.green,
                    durationMinutes: 30,
                  ),
                  _buildRiskOption(
                    label: 'Tinggi',
                    icon: Icons.warning,
                    color: Colors.red,
                    durationMinutes: 10,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => Get.back(),
                child: const Text('Batal'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRiskOption({
    required String label,
    required IconData icon,
    required Color color,
    required int durationMinutes,
  }) {
    return GestureDetector(
      onTap: () {
        Get.back(); // Tutup dialog
        // Navigasi ke SenamView dengan membawa durasi (dalam menit)
        Get.toNamed(Routes.SENAM, arguments: durationMinutes);
      },
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 40),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$durationMinutes menit',
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.pink[50],
      body: SafeArea(
        child: Column(
          children: [
            // Header dengan gradien
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.pink[100]!, Colors.pinkAccent.shade100],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(24),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.fitness_center, color: Colors.white, size: 32),
                      const SizedBox(width: 12),
                      const Text(
                        "Gerakan Senam Stroke",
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
                    "Lakukan gerakan-gerakan berikut secara rutin untuk membantu pemulihan dan pencegahan stroke.",
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // List gerakan
            Expanded(
              child: ListView.builder(
                itemCount: gerakanList.length,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemBuilder: (context, index) {
                  final item = gerakanList[index];
                  return _buildGerakanCard(item);
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.pink.shade100,
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: ElevatedButton.icon(
          onPressed: _showRiskSelectionDialog, // <-- Ubah di sini
          icon: const Icon(Icons.play_circle_fill, size: 28),
          label: const Text(
            "Mulai Senam",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.pinkAccent,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            elevation: 3,
          ),
        ),
      ),
    );
  }

  Widget _buildGerakanCard(Map<String, String> item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.pink.shade100,
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            _showDetailDialog(item);
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.pinkAccent.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(
                      item["icon"] ?? "🧘",
                      style: const TextStyle(fontSize: 28),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item["judul"] ?? "-",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.pink,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item["deskripsi"] ?? "-",
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[700],
                          height: 1.4,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.pinkAccent),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDetailDialog(Map<String, String> item) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.pinkAccent.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  item["icon"] ?? "🧘",
                  style: const TextStyle(fontSize: 48),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                item["judul"] ?? "-",
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.pink,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                item["deskripsi"] ?? "-",
                style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Get.back(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pinkAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const Text("Tutup"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
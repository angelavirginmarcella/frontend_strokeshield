import 'package:flutter/material.dart';
import 'package:flutter_capstoness/app/modules/screening/controllers/screening_controller.dart';
import 'package:get/get.dart';

class ScreeningView extends GetView<ScreeningController> {
  const ScreeningView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 8),
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                ),
                child: _buildDataMedisForm(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.pinkAccent, Colors.pink],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(24),
        ),
      ),
      child: Row(
        children: const [
          Icon(
            Icons.health_and_safety,
            color: Colors.white,
            size: 32,
          ),
          SizedBox(width: 12),
          Text(
            "Deteksi Dini Stroke",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataMedisForm() {
    final formKey = GlobalKey<FormState>();

    int? riwayatKeluarga;
    int? merokok;
    int? polaMakan;
    int? aktivitasFisik;
    int? jenisKelamin = int.tryParse(controller.jenisKelamin.text);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: StatefulBuilder(
        builder: (context, setState) {
          controller.jenisKelamin.addListener(() {
            if (jenisKelamin != int.tryParse(controller.jenisKelamin.text)) {
              if (context.mounted) {
                setState(() {
                  jenisKelamin = int.tryParse(controller.jenisKelamin.text);
                });
              }
            }
          });
          return Form(
            key: formKey,
            child: ListView(
              children: [
                const SizedBox(height: 8),

                // ================= DATA PRIBADI =================
                _buildSectionCard(
                  title: "Data Pribadi",
                  icon: Icons.person,
                  children: [
                    _buildTextFieldWithIcon(
                      label: "Umur",
                      controller: controller.umur,
                      icon: Icons.cake,
                      readOnly: true,
                    ),

                    const SizedBox(height: 12),

                    _buildRadioOption(
                      label: "Jenis Kelamin",
                      value: jenisKelamin,
                      options: const {
                        'Wanita': 1,
                        'Pria': 0,
                      },
                      isReadOnly: true,
                      onChanged: (val) {
                        setState(() {
                          jenisKelamin = val;
                          controller.jenisKelamin.text =
                              val.toString();
                        });
                      },
                    ),

                    const SizedBox(height: 12),

                    _buildTextFieldWithIcon(
                      label: "Berat Badan (kg)",
                      controller: controller.beratBadan,
                      icon: Icons.monitor_weight,
                      onChanged: (_) => controller.hitungBMI(),
                    ),

                    const SizedBox(height: 12),

                    _buildTextFieldWithIcon(
                      label: "Tinggi Badan (cm)",
                      controller: controller.tinggiBadan,
                      icon: Icons.height,
                      onChanged: (_) => controller.hitungBMI(),
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: _buildTextFieldWithIcon(
                            label: "BMI",
                            controller: controller.bmi,
                            icon: Icons.calculate,
                            readOnly: true,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.info_outline,
                            color: Colors.pinkAccent,
                          ),
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text(
                                  "Cara Menghitung BMI",
                                ),
                                content: const Text(
                                  "BMI = Berat Badan (kg) / "
                                  "(Tinggi Badan (m))²\n\n"
                                  "Contoh:\n"
                                  "60 / (1.6 × 1.6) = 23.4",
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context),
                                    child: const Text("Tutup"),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                // ================= GAYA HIDUP =================
                _buildSectionCard(
                  title: "Gaya Hidup & Riwayat",
                  icon: Icons.favorite,
                  children: [
                    _buildRadioOption(
                      label: "Riwayat Keluarga",
                      value: riwayatKeluarga,
                      options: const {
                        'YA': 1,
                        'TIDAK': 0,
                      },
                      onChanged: (val) {
                        setState(() {
                          riwayatKeluarga = val;
                          controller.riwayatKeluarga.text =
                              val.toString();
                        });
                      },
                    ),

                    const SizedBox(height: 4),
                    const Text(
                      "*Apakah ada riwayat keluarga yang terkena stroke?",
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                        fontStyle: FontStyle.italic,
                      ),
                    ),

                    const SizedBox(height: 14),

                    _buildRadioOption(
                      label: "Merokok",
                      value: merokok,
                      options: const {
                        'YA': 1,
                        'TIDAK': 0,
                      },
                      onChanged: (val) {
                        setState(() {
                          merokok = val;
                          controller.merokok.text =
                              val.toString();
                        });
                      },
                    ),

                    const SizedBox(height: 14),

                    _buildPolaMakanRadio(
                      value: polaMakan,
                      onChanged: (val) {
                        setState(() {
                          polaMakan = val;
                          controller.polaMakan.text =
                              val.toString();
                        });
                      },
                    ),

                    const SizedBox(height: 14),

                    _buildAktivitasFisikRadio(
                      value: aktivitasFisik,
                      onChanged: (val) {
                        setState(() {
                          aktivitasFisik = val;
                          controller.aktivitasFisik.text =
                              val.toString();
                        });
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                // ================= DATA MEDIS =================
                _buildSectionCard(
                  title: "Data Medis",
                  icon: Icons.monitor_heart,
                  children: [
                    _buildTextFieldWithIcon(
                      label: "Tekanan Darah",
                      controller: controller.tekananDarah,
                      icon: Icons.favorite,
                    ),

                    const SizedBox(height: 12),

                    _buildTextFieldWithIcon(
                      label: "Kolesterol",
                      controller: controller.kolesterol,
                      icon: Icons.science,
                    ),

                    const SizedBox(height: 12),

                    _buildTextFieldWithIcon(
                      label: "Gula Darah",
                      controller: controller.gulaDarah,
                      icon: Icons.water_drop,
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                // ================= BUTTON =================
                ElevatedButton(
                  onPressed: () async {
                    if (formKey.currentState!.validate()) {
                      if (riwayatKeluarga == null ||
                          merokok == null ||
                          polaMakan == null ||
                          aktivitasFisik == null ||
                          jenisKelamin == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Harap lengkapi semua pilihan',
                            ),
                            backgroundColor: Colors.orange,
                          ),
                        );
                        return;
                      }

                      await controller.predictStroke();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pinkAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 4,
                  ),
                  child: const Text(
                    'Prediksi Risiko Stroke',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // ================= HASIL =================
                Obx(() {
                  if (controller.result.value ==
                      'HASIL PREDIKSI') {
                    return const SizedBox();
                  }

                  final isHigh = controller.result.value
                      .contains("TINGGI");

                  return Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isHigh
                            ? [
                                Colors.pink.shade100,
                                Colors.pink.shade50,
                              ]
                            : [
                                Colors.pinkAccent,
                                Colors.pink,
                              ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.pinkAccent.withOpacity(0.25),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Text(
                      controller.result.value,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: isHigh
                            ? Colors.pink
                            : Colors.white,
                      ),
                    ),
                  );
                }),

                const SizedBox(height: 30),
              ],
            ),
          );
        },
      ),
    );
  }

  // ================= CARD SECTION =================
  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Card(
      elevation: 3,
      shadowColor: Colors.pink.withOpacity(0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor:
                      Colors.pinkAccent.withOpacity(0.12),
                  child: Icon(
                    icon,
                    color: Colors.pinkAccent,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.pink,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            ...children,
          ],
        ),
      ),
    );
  }

  // ================= TEXTFIELD =================
  Widget _buildTextFieldWithIcon({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    Function(String)? onChanged,
    bool readOnly = false,
  }) {
    return TextFormField(
      controller: controller,
      onChanged: onChanged,
      readOnly: readOnly,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(
          icon,
          color: Colors.pinkAccent,
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 18,
          horizontal: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: Colors.pinkAccent,
            width: 2,
          ),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Harap isi $label';
        }
        return null;
      },
    );
  }

  // ================= RADIO OPTION =================
  Widget _buildRadioOption({
    required String label,
    required int? value,
    required Map<String, int> options,
    required ValueChanged<int> onChanged,
    bool isReadOnly = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 10,
          children: options.entries.map((entry) {
            return ChoiceChip(
              label: Text(entry.key),
              selected: value == entry.value,
              selectedColor: Colors.pinkAccent,
              labelStyle: TextStyle(
                color: value == entry.value
                    ? Colors.white
                    : Colors.black87,
                fontWeight: FontWeight.w600,
              ),
              onSelected: isReadOnly ? null : (_) {
                onChanged(entry.value);
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  // ================= POLA MAKAN =================
  Widget _buildPolaMakanRadio({
    required int? value,
    required ValueChanged<int> onChanged,
  }) {
    const options = {
      0: (
        'Sehat',
        'Makan teratur dengan sayur, buah, dan makanan bergizi'
      ),
      1: (
        'Tidak Sehat',
        'Sering makan makanan berlemak, manis, atau instan'
      ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Pola Makan",
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 6),
        ...options.entries.map((entry) {
          return RadioListTile<int>(
            activeColor: Colors.pinkAccent,
            value: entry.key,
            groupValue: value,
            onChanged: (val) {
              if (val != null) onChanged(val);
            },
            title: Text(entry.value.$1),
            subtitle: Text(entry.value.$2),
            contentPadding: EdgeInsets.zero,
          );
        }).toList(),
      ],
    );
  }

  // ================= AKTIVITAS =================
  Widget _buildAktivitasFisikRadio({
    required int? value,
    required ValueChanged<int> onChanged,
  }) {
    const options = {
      0: (
        'Jarang',
        'Hampir tidak pernah olahraga atau hanya sesekali'
      ),
      1: (
        'Sedang',
        'Olahraga beberapa kali dalam seminggu'
      ),
      2: (
        'Sering',
        'Olahraga hampir setiap hari'
      ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Aktivitas Fisik",
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 6),
        ...options.entries.map((entry) {
          return RadioListTile<int>(
            activeColor: Colors.pinkAccent,
            value: entry.key,
            groupValue: value,
            onChanged: (val) {
              if (val != null) onChanged(val);
            },
            title: Text(entry.value.$1),
            subtitle: Text(entry.value.$2),
            contentPadding: EdgeInsets.zero,
          );
        }).toList(),
      ],
    );
  }
}
import 'package:flutter/material.dart';
import 'package:flutter_capstoness/app/modules/data_medis/controllers/data_medis_controller.dart';

class DataMedisView extends StatefulWidget {
  const DataMedisView({Key? key}) : super(key: key);

  @override
  _DataMedisPageState createState() => _DataMedisPageState();
}

class _DataMedisPageState extends State<DataMedisView> {
  final _formKey = GlobalKey<FormState>();
  final DataMedisController controller = DataMedisController();
  String hasilPrediksi = '';

  // Nilai default untuk dropdown yang menggunakan integer string
  String? riwayatKeluargaValue;
  String? merokokValue;
  String? polaMakanValue;
  String? aktivitasFisikValue;
  String? jenisKelaminValue;

  Widget _buildTextField(String label, TextEditingController textController, {TextInputType? keyboardType}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: TextFormField(
        controller: textController,
        keyboardType: keyboardType ?? TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
          suffixIcon: label == "BMI"
              ? IconButton(
                  icon: const Icon(Icons.info_outline),
                  onPressed: () {
                    _showBmiInfo();
                  },
                )
              : null,
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Harap isi $label';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildDropdown(String label, String? currentValue, List<Map<String, String>> items, Function(String?) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: DropdownButtonFormField<String>(
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
        ),
        value: currentValue,
        items: items
            .map((item) => DropdownMenuItem<String>(
                  value: item['value'],
                  child: Text(item['label']!),
                ))
            .toList(),
        onChanged: onChanged,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Harap pilih $label';
          }
          return null;
        },
      ),
    );
  }

  void _showBmiInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cara Menghitung BMI'),
        content: const Text(
            'BMI dihitung dengan rumus: Berat Badan (kg) / (Tinggi Badan (m))^2\nContoh: Berat 60kg, Tinggi 1.6m, maka BMI = 60 / (1.6*1.6) = 23.4'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Tutup')),
        ],
      ),
    );
  }

  @override
  void dispose() {
    controller.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Form Data Medis'),
        backgroundColor: Colors.pinkAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _buildTextField("Tekanan Darah", controller.tekananDarah, keyboardType: TextInputType.number),
              _buildTextField("Kolesterol", controller.kolesterol, keyboardType: TextInputType.number),
              _buildTextField("Gula Darah", controller.gulaDarah, keyboardType: TextInputType.number),

              // Dropdown Riwayat Keluarga YA=1 TIDAK=0
              _buildDropdown(
                "Riwayat Keluarga",
                riwayatKeluargaValue,
                [
                  {'value': '1', 'label': 'YA'},
                  {'value': '0', 'label': 'TIDAK'},
                ],
                (val) {
                  setState(() {
                    riwayatKeluargaValue = val;
                    controller.riwayatKeluarga.text = val ?? '';
                  });
                },
              ),

              // Dropdown Merokok YA=1 TIDAK=0
              _buildDropdown(
                "Merokok",
                merokokValue,
                [
                  {'value': '1', 'label': 'YA'},
                  {'value': '0', 'label': 'TIDAK'},
                ],
                (val) {
                  setState(() {
                    merokokValue = val;
                    controller.merokok.text = val ?? '';
                  });
                },
              ),

              // Dropdown Pola Makan (Tidak Sehat=1, Sehat=0)
              _buildDropdown(
                "Pola Makan",
                polaMakanValue,
                [
                  {'value': '1', 'label': 'Tidak Sehat'},
                  {'value': '0', 'label': 'Sehat'},
                ],
                (val) {
                  setState(() {
                    polaMakanValue = val;
                    controller.polaMakan.text = val ?? '';
                  });
                },
              ),

              // Dropdown Aktivitas Fisik (Sering=2, Sedang=1, Jarang=0)
              _buildDropdown(
                "Aktivitas Fisik",
                aktivitasFisikValue,
                [
                  {'value': '2', 'label': 'Sering'},
                  {'value': '1', 'label': 'Sedang'},
                  {'value': '0', 'label': 'Jarang'},
                ],
                (val) {
                  setState(() {
                    aktivitasFisikValue = val;
                    controller.aktivitasFisik.text = val ?? '';
                  });
                },
              ),

              _buildTextField("Umur", controller.umur, keyboardType: TextInputType.number),

              // Dropdown Jenis Kelamin (Wanita=1, Pria=0)
              _buildDropdown(
                "Jenis Kelamin",
                jenisKelaminValue,
                [
                  {'value': '1', 'label': 'Wanita'},
                  {'value': '0', 'label': 'Pria'},
                ],
                (val) {
                  setState(() {
                    jenisKelaminValue = val;
                    controller.jenisKelamin.text = val ?? '';
                  });
                },
              ),

              _buildTextField("Berat Badan (kg)", controller.beratBadan, keyboardType: TextInputType.number),
              _buildTextField("Tinggi Badan (cm)", controller.tinggiBadan, keyboardType: TextInputType.number),

              _buildTextField("BMI", controller.bmi, keyboardType: TextInputType.number),

              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    setState(() {
                      hasilPrediksi = controller.prediksiStroke();
                    });
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pinkAccent,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                ),
                child: const Text('Prediksi', style: TextStyle(fontSize: 16)),
              ),

              const SizedBox(height: 20),
              if (hasilPrediksi.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: hasilPrediksi.contains("Tinggi")
                        ? Colors.pink.shade50
                        : Colors.pinkAccent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    hasilPrediksi,
                    style: TextStyle(
                      fontSize: 18,
                      color: hasilPrediksi.contains("Tinggi")
                          ? Colors.pink
                          : Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

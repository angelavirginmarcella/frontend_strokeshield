import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/register_controller.dart';

class RegisterView extends StatelessWidget {
  final RegisterController controller = Get.put(RegisterController());
  final RxBool obscurePassword = true.obs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset(
                'assets/images/logo_stroke.png',
                height: 120,
              ),
              SizedBox(height: 30),

              Text(
                'Pencegahan dan Deteksi Dini Stroke',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              SizedBox(height: 50),

              _buildTextField(
                controller: controller.nameController,
                icon: Icons.person,
                hintText: 'Masukkan Nama',
              ),
              SizedBox(height: 15),

              _buildTextField(
                controller: controller.emailController,
                icon: Icons.email,
                hintText: 'Masukkan Email',
              ),
              SizedBox(height: 15),

              _buildDatePicker(context),
              SizedBox(height: 15),

              _buildDropdownField(),
              SizedBox(height: 15),

              _buildTextField(
                controller: controller.tinggiBadanController,
                icon: Icons.height,
                hintText: 'Masukkan Tinggi Badan (cm)',
                keyboardType: TextInputType.number,
              ),
              SizedBox(height: 15),

              Obx(() => _buildPasswordField()),
              SizedBox(height: 30),

              Obx(() => ElevatedButton(
                onPressed: controller.isLoading.value ? null : () {
                  print("Tombol Registrasi Ditekan!");
                  controller.registerUser();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pink[600],
                  minimumSize: Size(double.infinity, 55),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(40),
                  ),
                  elevation: 6,
                ),
                child: controller.isLoading.value
                    ? CircularProgressIndicator(color: Colors.white)
                    : Text(
                        'Registrasi',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                      ),
              )),
              SizedBox(height: 20),

              TextButton(
                onPressed: () => Get.back(),
                child: Text(
                  'Sudah punya akun? Masuk',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.pink[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required IconData icon,
    required String hintText,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: Colors.pink[300]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: TextStyle(fontSize: 16),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.pink[400]),
          hintText: hintText,
          hintStyle: TextStyle(color: Colors.grey[600]),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 18, horizontal: 20),
        ),
      ),
    );
  }

  Widget _buildPasswordField() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: Colors.pink[300]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: controller.passwordController,
        obscureText: obscurePassword.value,
        style: TextStyle(fontSize: 16),
        decoration: InputDecoration(
          prefixIcon: Icon(Icons.lock, color: Colors.pink[400]),
          hintText: 'Masukkan Password',
          hintStyle: TextStyle(color: Colors.grey[600]),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 18, horizontal: 20),
          suffixIcon: IconButton(
            icon: Icon(
              obscurePassword.value ? Icons.visibility_off : Icons.visibility,
              color: Colors.pink[400],
            ),
            onPressed: () {
              obscurePassword.value = !obscurePassword.value;
            },
          ),
        ),
      ),
    );
  }

  Widget _buildDatePicker(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: Colors.pink[300]!),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: controller.tanggalLahirController,
        readOnly: true,
        onTap: () async {
          DateTime? pickedDate = await showDatePicker(
            context: context,
            initialDate: DateTime.now(),
            firstDate: DateTime(1900),
            lastDate: DateTime.now(),
          );
          if (pickedDate != null) {
            String formattedDate = "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}";
            controller.tanggalLahirController.text = formattedDate;
          }
        },
        style: TextStyle(fontSize: 16),
        decoration: InputDecoration(
          prefixIcon: Icon(Icons.calendar_today, color: Colors.pink[400]),
          hintText: 'Tanggal Lahir',
          hintStyle: TextStyle(color: Colors.grey[600]),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 18, horizontal: 20),
        ),
      ),
    );
  }

  Widget _buildDropdownField() {
    return Obx(() => Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: Colors.pink[300]!),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: Row(
        children: [
          Icon(Icons.person_outline, color: Colors.pink[400]),
          SizedBox(width: 15),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: controller.jenisKelamin.value.isEmpty ? null : controller.jenisKelamin.value,
                hint: Text('Jenis Kelamin', style: TextStyle(color: Colors.grey[600], fontSize: 16)),
                isExpanded: true,
                icon: Icon(Icons.arrow_drop_down, color: Colors.pink[400]),
                items: [
                  DropdownMenuItem(value: '0', child: Text('Pria', style: TextStyle(fontSize: 16))),
                  DropdownMenuItem(value: '1', child: Text('Wanita', style: TextStyle(fontSize: 16))),
                ],
                onChanged: (val) {
                  if (val != null) {
                    controller.jenisKelamin.value = val;
                  }
                },
              ),
            ),
          ),
        ],
      ),
    ));
  }
}

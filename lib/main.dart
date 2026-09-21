import 'package:flutter/material.dart';
import 'package:flutter_capstoness/app/modules/user_controller.dart';
import 'package:flutter_capstoness/app/routes/app_pages.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'app/services/api_service.dart';
import 'app/services/fcm_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  ); // Inisialisasi Firebase
  Get.put(UserController());
  await initializeDateFormatting('id_ID', null); // ✅ Inisialisasi locale

  Get.put(ApiService());

  runApp(
    GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Stroke Shield',
      theme: ThemeData(
        primarySwatch: Colors.pink,
        fontFamily: 'Roboto',
      ),
      initialRoute: AppPages.INITIAL,
      getPages: AppPages.routes,
    ),
  );
}

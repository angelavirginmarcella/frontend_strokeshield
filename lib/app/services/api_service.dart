import 'dart:convert';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class ApiService extends GetxService {
  // final String baseUrl = "https://51ef-2400-9800-aa0-da93-cd70-792f-eab0-5de9.ngrok-free.app";
  final String baseUrl = "https://burro-growing-falcon.ngrok-free.app";

  // ================== REGISTER ==================
  Future<Map<String, dynamic>> register({
    required String nama,
    required String email,
    required String password,
  }) async {
    final url = Uri.parse("$baseUrl/api/register");
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({"nama": nama, "email": email, "password": password}),
    );
    return _handleResponse(response);
  }

  // ================== LOGIN ==================
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final url = Uri.parse("$baseUrl/api/login");
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({"email": email, "password": password}),
    );

    final data = _handleResponse(response);
    if (data['status'] == 'success') {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', data['data']['access_token']);
    }
    return data;
  }

  // ================== SEND OTP ==================
  Future<Map<String, dynamic>> sendOtp(String email) async {
    final url = Uri.parse("$baseUrl/api/forgot-password");
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({"email": email}),
    );
    return _handleResponse(response);
  }

  // ================== VERIFY OTP ==================
  Future<Map<String, dynamic>> verifyOtp({
    required String email,
    required String otp,
  }) async {
    final url = Uri.parse("$baseUrl/verify-otp");
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({"email": email, "otp": otp}),
    );
    return _handleResponse(response);
  }

  // ================== GET ALL USERS ==================
  Future<List<dynamic>> getAllUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) throw Exception('Token tidak ditemukan');

    final url = Uri.parse("$baseUrl/users");
    final response = await http.get(
      url,
      headers: {'Content-Type': 'application/json', 'X-Token': 'Bearer $token'},
    );

    final data = _handleResponse(response);
    if (data['status'] == 'success') {
      return data['data'];
    } else {
      throw Exception(data['message'] ?? 'Gagal mengambil data user');
    }
  }

  Future<Map<String, dynamic>> deteksiStroke(Map<String, dynamic> data) async {
    final url = Uri.parse("$baseUrl/api/deteksi-stroke");

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );

    return jsonDecode(response.body);
  }

  // ================== HANDLE RESPONSE ==================
  Map<String, dynamic> _handleResponse(http.Response response) {
    try {
      return jsonDecode(response.body);
    } catch (_) {
      throw Exception('Gagal mengurai respons dari server');
    }
  }

  // ================== LOGIN GOOGLE (FLUTTER) ==================
  Future<Map<String, dynamic>> loginWithGoogle(String idToken) async {
    final url = Uri.parse("$baseUrl/api/auth/google/flutter");

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'idToken': idToken}),
    );

    final data = _handleResponse(response);

    if (data['status'] == 'success') {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', data['data']['access_token']);
      await prefs.setString('user_email', data['data']['email']);
      await prefs.setString('user_name', data['data']['nama']);
      await prefs.setString('user_photo', data['data']['foto_profil'] ?? '');
      await prefs.setString('user_id', data['data']['id'].toString());
    }

    return data;
  }

  Future<List<Map<String, dynamic>>> getScreeningHistory(String userId) async {
    final url = Uri.parse('$baseUrl/api/screening-history/$userId');
    final response = await http.get(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    final body = jsonDecode(response.body);

    if (body['status'] == 'success') {
      final List<dynamic> rawData = body['data'];
      return rawData.cast<Map<String, dynamic>>();
    } else {
      throw Exception(body['message'] ?? 'Gagal ambil riwayat screening');
    }
  }

  Future<Map<String, dynamic>> updateProfile({
    required String userId,
    required String nama,
    required String email,
    required String password,
    String? fotoProfil,
  }) async {
    final url = Uri.parse("$baseUrl/api/user/$userId");
    final Map<String, dynamic> body = {
      "nama": nama,
      "email": email,
    };
    if (password.isNotEmpty) {
      body["password"] = password;
    }
    if (fotoProfil != null) {
      body["foto_profil"] = fotoProfil;
    }
    final response = await http.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    return jsonDecode(response.body);
  }

  // ================== SENAM HISTORY ==================
  Future<Map<String, dynamic>> addSenamHistory({
    required String userId,
    required String gerakanName,
    required double akurasi,
    required int waktu,
  }) async {
    final url = Uri.parse("$baseUrl/api/senam-history");
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "user_id": userId,
        "gerakan_name": gerakanName,
        "akurasi": akurasi,
        "waktu": waktu,
      }),
    );
    return jsonDecode(response.body);
  }

  Future<List<Map<String, dynamic>>> getSenamHistory(String userId) async {
    final url = Uri.parse('$baseUrl/api/senam-history/$userId');
    final response = await http.get(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    final body = jsonDecode(response.body);

    if (body['status'] == 'success') {
      final List<dynamic> rawData = body['data'];
      return rawData.cast<Map<String, dynamic>>();
    } else {
      throw Exception(body['message'] ?? 'Gagal ambil histori gerakan senam');
    }
  }
}

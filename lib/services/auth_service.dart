
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';

class AuthService {
  static const String _tokenKey = 'token';
  static const String _userKey = 'user';

  static Future<void> _saveUser(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user));
  }

  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.auth}/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
      }),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode != 201) {
      throw Exception(result['message'] ?? 'Registrasi gagal');
    }

    return Map<String, dynamic>.from(result);
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.auth}/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(result['message'] ?? 'Login gagal');
    }

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_tokenKey, result['token']);

    final user = Map<String, dynamic>.from(result['data']);
    await _saveUser(user);

    return result;
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<Map<String, dynamic>?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userString = prefs.getString(_userKey);

    if (userString == null) return null;

    return Map<String, dynamic>.from(jsonDecode(userString));
  }

  static Future<Map<String, dynamic>> getProfileFromServer() async {
    final token = await getToken();

    if (token == null) {
      throw Exception('Token login tidak ditemukan');
    }

    final response = await http.get(
      Uri.parse('${ApiConfig.auth}/profile'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    final result = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(result['message'] ?? 'Gagal mengambil profil');
    }

    final user = Map<String, dynamic>.from(result['data']);
    await _saveUser(user);

    return user;
  }

  // UPDATE NAMA DAN EMAIL
  static Future<Map<String, dynamic>> updateProfile({
    required String name,
    required String email,
  }) async {
    final token = await getToken();

    if (token == null) {
      throw Exception('Token login tidak ditemukan');
    }

    final response = await http.put(
      Uri.parse('${ApiConfig.auth}/profile'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'name': name,
        'email': email,
      }),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(result['message'] ?? 'Gagal memperbarui profil');
    }

    final user = Map<String, dynamic>.from(result['data']);
    await _saveUser(user);

    return user;
  }

  // UPLOAD FOTO PROFIL
  static Future<Map<String, dynamic>> uploadProfileImage({
    required Uint8List imageBytes,
    required String fileName,
  }) async {
    final token = await getToken();

    if (token == null) {
      throw Exception('Token login tidak ditemukan');
    }

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('${ApiConfig.auth}/profile/image'),
    );

    request.headers['Authorization'] = 'Bearer $token';

    request.files.add(
      http.MultipartFile.fromBytes(
        'image',
        imageBytes,
        filename: fileName,
      ),
    );

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    final result = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(result['message'] ?? 'Upload foto gagal');
    }

    final currentUser = await getUser();

    if (currentUser != null) {
      currentUser['profile_image'] =
          result['data']['profile_image'];
      await _saveUser(currentUser);
    }

    return Map<String, dynamic>.from(result);
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }
}

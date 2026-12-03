import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';

class FavoriteService {
  static Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  static Future<Map<String, String>> _headers() async {
    final token = await _getToken();

    if (token == null) {
      throw Exception('Silakan login terlebih dahulu');
    }

    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // Mengambil semua favorite
  static Future<List<dynamic>> getFavorites() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/favorites'),
      headers: await _headers(),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode == 200 && result['success'] == true) {
      return result['data'];
    }

    throw Exception(result['message'] ?? 'Gagal mengambil favorite');
  }

  // Menambahkan favorite
  static Future<void> addFavorite(int productId) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/favorites'),
      headers: await _headers(),
      body: jsonEncode({'product_id': productId}),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode != 201 || result['success'] != true) {
      throw Exception(result['message'] ?? 'Gagal menambahkan favorite');
    }
  }

  // Menghapus favorite
  static Future<void> removeFavorite(int productId) async {
    final response = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}/favorites/$productId'),
      headers: await _headers(),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode != 200 || result['success'] != true) {
      throw Exception(result['message'] ?? 'Gagal menghapus favorite');
    }
  }

  // Mengecek status favorite
  static Future<bool> checkFavorite(int productId) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/favorites/check/$productId'),
      headers: await _headers(),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode == 200 && result['success'] == true) {
      return result['isFavorite'] == true;
    }

    throw Exception(result['message'] ?? 'Gagal mengecek favorite');
  }

  // Toggle: jika sudah favorite, hapus; jika belum, tambahkan
  static Future<bool> toggleFavorite(int productId) async {
    final isFavorite = await checkFavorite(productId);

    if (isFavorite) {
      await removeFavorite(productId);
      return false;
    } else {
      await addFavorite(productId);
      return true;
    }
  }
}
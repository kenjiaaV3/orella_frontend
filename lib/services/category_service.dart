
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'auth_service.dart';

class CategoryService {
  static Future<Map<String, String>> _headers() async {
    final token = await AuthService.getToken();

    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  static Future<List<dynamic>> getCategories() async {
    final response = await http.get(
      Uri.parse(ApiConfig.categories),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode == 200 && result['success'] == true) {
      return result['data'] ?? [];
    }

    throw Exception(result['message'] ?? 'Gagal mengambil kategori');
  }

  static Future<void> createCategory({
    required String name,
    String description = '',
  }) async {
    final response = await http.post(
      Uri.parse(ApiConfig.categories),
      headers: await _headers(),
      body: jsonEncode({
        'name': name,
        'description': description,
      }),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode != 201 || result['success'] != true) {
      throw Exception(result['message'] ?? 'Gagal menambahkan kategori');
    }
  }

  static Future<void> updateCategory({
    required int id,
    required String name,
    String description = '',
  }) async {
    final response = await http.put(
      Uri.parse('${ApiConfig.categories}/$id'),
      headers: await _headers(),
      body: jsonEncode({
        'name': name,
        'description': description,
      }),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode != 200 || result['success'] != true) {
      throw Exception(result['message'] ?? 'Gagal mengedit kategori');
    }
  }

  static Future<void> deleteCategory(int id) async {
    final response = await http.delete(
      Uri.parse('${ApiConfig.categories}/$id'),
      headers: await _headers(),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode != 200 || result['success'] != true) {
      throw Exception(result['message'] ?? 'Gagal menghapus kategori');
    }
  }
}

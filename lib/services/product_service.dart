
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../config/api_config.dart';
import 'auth_service.dart';

class ProductService {
  static Future<List<dynamic>> getProducts() async {
    final response = await http.get(
      Uri.parse(ApiConfig.products),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode == 200 && result['success'] == true) {
      return result['data'] ?? [];
    }

    throw Exception(
      result['message'] ?? 'Gagal mengambil produk',
    );
  }

  static Future<Map<String, String>> _headers() async {
    final token = await AuthService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Token login tidak ditemukan');
    }

    // Jangan menambahkan Content-Type secara manual.
    // MultipartRequest akan membuat boundary sendiri.
    return {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    };
  }

  static Future<http.MultipartRequest> _createMultipartRequest({
    required String method,
    required String url,
    required String categoryId,
    required String name,
    required String description,
    required String price,
    required String stock,
    required bool isCustomizable,
    XFile? image,
  }) async {
    final request = http.MultipartRequest(
      method,
      Uri.parse(url),
    );

    request.headers.addAll(await _headers());

    request.fields.addAll({
      'category_id': categoryId,
      'name': name,
      'description': description,
      'price': price,
      'stock': stock,
      'is_customizable': isCustomizable.toString(),
    });

    if (image != null) {
      final bytes = await image.readAsBytes();

      if (bytes.isEmpty) {
        throw Exception('File foto kosong atau gagal dibaca');
      }

      if (bytes.length > 2 * 1024 * 1024) {
        throw Exception('Ukuran foto maksimal 2 MB');
      }

      final extension = image.name
          .split('.')
          .last
          .toLowerCase();

      const allowedExtensions = [
        'jpg',
        'jpeg',
        'png',
        'webp',
      ];

      if (!allowedExtensions.contains(extension)) {
        throw Exception(
          'Format foto harus JPG, JPEG, PNG, atau WEBP',
        );
      }

      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          bytes,
          filename: image.name,
        ),
      );
    }

    return request;
  }

  static Future<Map<String, dynamic>> _sendRequest(
    http.MultipartRequest request,
  ) async {
    try {
      final response = await request.send();

      final body = await response.stream.bytesToString();

      Map<String, dynamic> result;

      try {
        result = jsonDecode(body) as Map<String, dynamic>;
      } catch (_) {
        throw Exception(
          'Server memberikan respons tidak valid '
          '(HTTP ${response.statusCode})',
        );
      }

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          result['success'] == true) {
        return result;
      }

      throw Exception(
        result['message'] ??
            result['error'] ??
            'Permintaan gagal (HTTP ${response.statusCode})',
      );
    } catch (e) {
      if (e is Exception) {
        rethrow;
      }

      throw Exception('Gagal menghubungi server: $e');
    }
  }

  // ==========================================
  // CREATE PRODUCT
  // ==========================================
  static Future<void> createProduct({
    required String categoryId,
    required String name,
    required String description,
    required String price,
    required String stock,
    required bool isCustomizable,
    XFile? image,
  }) async {
    final request = await _createMultipartRequest(
      method: 'POST',
      url: ApiConfig.products,
      categoryId: categoryId,
      name: name,
      description: description,
      price: price,
      stock: stock,
      isCustomizable: isCustomizable,
      image: image,
    );

    print('========== CREATE PRODUCT ==========');
    print('IMAGE DIPILIH: ${image != null}');
    print('IMAGE NAME: ${image?.name}');
    print('TOTAL FILE: ${request.files.length}');
    print('FIELDS: ${request.fields}');

    await _sendRequest(request);
  }

  // ==========================================
  // UPDATE PRODUCT
  // ==========================================
  static Future<void> updateProduct({
    required int id,
    required String categoryId,
    required String name,
    required String description,
    required String price,
    required String stock,
    required bool isCustomizable,
    XFile? image,
  }) async {
    final request = await _createMultipartRequest(
      method: 'PUT',
      url: '${ApiConfig.products}/$id',
      categoryId: categoryId,
      name: name,
      description: description,
      price: price,
      stock: stock,
      isCustomizable: isCustomizable,
      image: image,
    );

    print('========== UPDATE PRODUCT ==========');
    print('PRODUCT ID: $id');
    print('IMAGE DIPILIH: ${image != null}');
    print('IMAGE NAME: ${image?.name}');
    print('TOTAL FILE: ${request.files.length}');
    print('FIELDS: ${request.fields}');

    await _sendRequest(request);
  }

  // ==========================================
  // DELETE PRODUCT
  // ==========================================
  static Future<void> deleteProduct(int id) async {
    final response = await http.delete(
      Uri.parse('${ApiConfig.products}/$id'),
      headers: await _headers(),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode != 200 ||
        result['success'] != true) {
      throw Exception(
        result['message'] ?? 'Gagal menghapus produk',
      );
    }
  }
}

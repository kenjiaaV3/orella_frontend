
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'auth_service.dart';

class OrderService {
  // =========================================
  // MEMBUAT PESANAN CUSTOMER
  // =========================================

  static Future<Map<String, dynamic>> createOrder({
    required String shippingAddress,
    required List<Map<String, dynamic>> items,
  }) async {
    final token = await AuthService.getToken();

    if (token == null) {
      throw Exception('Silakan login terlebih dahulu');
    }

    final response = await http.post(
      Uri.parse(ApiConfig.orders),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'shipping_address': shippingAddress,
        'items': items,
      }),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode == 201 &&
        result['success'] == true) {
      return Map<String, dynamic>.from(result);
    }

    throw Exception(
      result['message'] ?? 'Gagal membuat pesanan',
    );
  }

  // =========================================
  // MENGAMBIL RIWAYAT PESANAN CUSTOMER
  // =========================================

  static Future<List<dynamic>> getMyOrders() async {
    final token = await AuthService.getToken();

    if (token == null) {
      throw Exception('Silakan login terlebih dahulu');
    }

    final response = await http.get(
      Uri.parse('${ApiConfig.orders}/my-orders'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    final result = jsonDecode(response.body);

    if (response.statusCode == 200 &&
        result['success'] == true) {
      return List<dynamic>.from(result['data'] ?? []);
    }

    throw Exception(
      result['message'] ??
          'Gagal mengambil riwayat pesanan',
    );
  }

  // =========================================
  // MENGAMBIL DETAIL PESANAN
  // =========================================

  static Future<Map<String, dynamic>> getOrderById(
    int orderId,
  ) async {
    final token = await AuthService.getToken();

    if (token == null) {
      throw Exception('Silakan login terlebih dahulu');
    }

    final response = await http.get(
      Uri.parse('${ApiConfig.orders}/$orderId'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    final result = jsonDecode(response.body);

    if (response.statusCode == 200 &&
        result['success'] == true) {
      return Map<String, dynamic>.from(result['data']);
    }

    throw Exception(
      result['message'] ?? 'Gagal mengambil detail pesanan',
    );
  }

  // =========================================
  // MENGAMBIL SEMUA PESANAN ADMIN
  // =========================================

  static Future<List<dynamic>> getAllOrders() async {
    final token = await AuthService.getToken();

    if (token == null) {
      throw Exception('Silakan login terlebih dahulu');
    }

    final response = await http.get(
      Uri.parse('${ApiConfig.orders}/admin'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    final result = jsonDecode(response.body);

    if (response.statusCode == 200 &&
        result['success'] == true) {
      return List<dynamic>.from(result['data'] ?? []);
    }

    throw Exception(
      result['message'] ?? 'Gagal mengambil semua pesanan',
    );
  }

  // =========================================
  // MENGUBAH STATUS PESANAN ADMIN
  // =========================================

  static Future<Map<String, dynamic>> updateOrderStatus({
    required int orderId,
    required String status,
  }) async {
    final token = await AuthService.getToken();

    if (token == null) {
      throw Exception('Silakan login terlebih dahulu');
    }

    final response = await http.patch(
      Uri.parse('${ApiConfig.orders}/$orderId/status'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'status': status,
      }),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode == 200 &&
        result['success'] == true) {
      return Map<String, dynamic>.from(result);
    }

    throw Exception(
      result['message'] ?? 'Gagal mengubah status pesanan',
    );
  }
}

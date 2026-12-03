
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'auth_service.dart';

class CustomerService {
  static Future<List<dynamic>> getCustomers() async {
    final token = await AuthService.getToken();

    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/users'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    final result = jsonDecode(response.body);

    if (response.statusCode == 200 && result['success'] == true) {
      return result['data'] ?? [];
    }

    throw Exception(
      result['message'] ?? 'Gagal mengambil data pelanggan',
    );
  }

  static Future<Map<String, dynamic>> getCustomerById(int id) async {
    final token = await AuthService.getToken();

    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/users/$id'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    final result = jsonDecode(response.body);

    if (response.statusCode == 200 && result['success'] == true) {
      return Map<String, dynamic>.from(result['data']);
    }

    throw Exception(
      result['message'] ?? 'Gagal mengambil detail pelanggan',
    );
  }
}

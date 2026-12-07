import 'dart:convert';

import 'package:campusly/config/api_config.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class AdminService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  //get auth token
  static Future<String> _getToken() async {
    final token = await _storage.read(key: 'auth_token');
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found');
    }
    return token;
  }

  //get admin dashboard stats
  static Future<Map<String, dynamic>> getDashboardStats() async {
    final token = await _getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/admin/dashboard'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final data = jsonDecode(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    }

    throw Exception(data['message'] ?? 'Failed to fetch dashboard stats');
  }

  //get admin events
  static Future<Map<String, dynamic>> getEvents({
    int page = 1,
    int limit = 20,
    String? search,
    String? status,
  }) async {
    final token = await _getToken();
    final queryParameters = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
    };
    if (search != null && search.isNotEmpty) {
      queryParameters['search'] = search;
    }

    if (status != null && status.isNotEmpty) {
      queryParameters['status'] = status;
    }

    final uri = Uri.parse(
      '$baseUrl/admin/events',
    ).replace(queryParameters: queryParameters);

    final response = await http.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final data = jsonDecode(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    }

    throw Exception(data['message'] ?? 'Failed to fetch events');
  }

  //approve event
  static Future<Map<String, dynamic>> approveEvent(int eventId) async {
    final token = await _getToken();
    final response = await http.patch(
      Uri.parse('$baseUrl/admin/events/$eventId/approve'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final data = jsonDecode(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    }

    throw Exception(data['message'] ?? 'Failed to approve event');
  }

  //reject event
  static Future<Map<String, dynamic>> rejectEvent(int eventId) async {
    final token = await _getToken();
    final response = await http.patch(
      Uri.parse('$baseUrl/admin/events/$eventId/reject'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final data = jsonDecode(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    }

    throw Exception(data['message'] ?? 'Failed to reject event');
  }
}

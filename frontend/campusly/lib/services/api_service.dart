import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:campusly/config/api_config.dart';

class ApiService {
  static const FlutterSecureStorage _storage =
  FlutterSecureStorage();

  // =========================
  // REGISTER
  // =========================

  static Future<Map<String, dynamic>> register({
    required String fullName,
    required String email,
    required String password,
    required String university,
    required String course,
    required String yearOfStudy,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'fullName': fullName,
        'email': email,
        'password': password,
        'university': university,
        'course': course,
        'yearOfStudy': yearOfStudy,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return data;
    }

    throw Exception(
      data['message'] ?? 'Registration failed',
    );
  }

  // =========================
  // LOGIN
  // =========================

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return data;
    }

    throw Exception(
      data['message'] ?? 'Login failed',
    );
  }

  // =========================
  // GET AUTH TOKEN
  // =========================

  static Future<String> _getToken() async {
    final token = await _storage.read(
      key: 'auth_token',
    );

    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found');
    }

    return token;
  }

  // =========================
  // ADMIN: GET USERS
  // =========================

  static Future<Map<String, dynamic>> getAdminUsers({
    int page = 1,
    int limit = 20,
    String? search,
    String? role,
    String? verified,
  }) async {
    final token = await _getToken();

    final queryParameters = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
    };

    if (search != null && search.isNotEmpty) {
      queryParameters['search'] = search;
    }

    if (role != null && role.isNotEmpty) {
      queryParameters['role'] = role;
    }

    if (verified != null && verified.isNotEmpty) {
      queryParameters['verified'] = verified;
    }

    final uri = Uri.parse(
      '$baseUrl/admin/users',
    ).replace(
      queryParameters: queryParameters,
    );

    final response = await http.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final data = jsonDecode(response.body);

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return data;
    }

    throw Exception(
      data['message'] ?? 'Failed to fetch users',
    );
  }

  // =========================
  // ADMIN: VERIFY USER
  // =========================

  static Future<Map<String, dynamic>> verifyAdminUser(
      int userId,
      ) async {
    final token = await _getToken();

    final response = await http.patch(
      Uri.parse(
        '$baseUrl/admin/users/$userId/verify',
      ),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final data = jsonDecode(response.body);

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return data;
    }

    throw Exception(
      data['message'] ?? 'Failed to verify user',
    );
  }

  // =========================
  // ADMIN: UPDATE USER ROLE
  // =========================

  static Future<Map<String, dynamic>> updateAdminUserRole({
    required int userId,
    required String role,
  }) async {
    final token = await _getToken();

    final response = await http.patch(
      Uri.parse(
        '$baseUrl/admin/users/$userId/role',
      ),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'role': role,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return data;
    }

    throw Exception(
      data['message'] ?? 'Failed to update user role',
    );
  }
}
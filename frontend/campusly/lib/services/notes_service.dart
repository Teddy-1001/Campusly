import 'dart:convert';
import 'dart:io';

import 'package:campusly/config/api_config.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

class NotesService {
  // static const String baseUrl = 'http://10.0.2.2:4000/api/notes';

  static Future<Map<String, dynamic>> uploadNote({
    required File file,
    required String token,
    required String title,
    required String course,
    required String academicYear,
    required String semester,
    required String unitName,
    required String noteType,
    required String visibility,
    required int pageCount,
  }) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/notes/upload'),
      );

      request.headers['Authorization'] = 'Bearer $token';

      request.fields.addAll({
        'title': title,
        'course': course,
        'academicYear': academicYear,
        'semester': semester,
        'unitName': unitName,
        'noteType': noteType,
        'visibility': visibility,
        'pageCount': pageCount.toString(),
      });

      request.files.add(
        await http.MultipartFile.fromPath(
          'file',
          file.path,
          filename: file.uri.pathSegments.last,
          contentType: MediaType('application', 'pdf'),
        ),
      );

      print('Uploading note...');
      print('URL: ${request.url}');
      print('File: ${file.path}');
      print('Fields: ${request.fields}');

      final streamedResponse = await request.send();

      final response = await http.Response.fromStream(streamedResponse);

      // Print actual server response
      print('Upload Status: ${response.statusCode}');
      print('Upload Response: ${response.body}');

      final dynamic decodedData = jsonDecode(response.body);

      if (decodedData is! Map<String, dynamic>) {
        throw Exception('Unexpected response from server.');
      }

      if (response.statusCode == 201 && decodedData['success'] == true) {
        print('Note uploaded successfully!');
        return decodedData;
      }

      throw Exception(decodedData['message'] ?? 'Failed to upload notes.');
    } on SocketException {
      throw Exception('Unable to connect to Campusly server.');
    } on FormatException {
      throw Exception('Invalid response received from server.');
    }
  }

  static Future<List<Map<String, dynamic>>> fetchMyNotes({
    required String token,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/notes/my-notes'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      print('My Notes Status: ${response.statusCode}');
      print('My Notes Response: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        return List<Map<String, dynamic>>.from(data['notes']);
      }

      throw Exception(data['message'] ?? 'Failed to fetch your notes.');
    } on SocketException {
      throw Exception('Unable to connect to Campusly server.');
    } on FormatException {
      throw Exception('Invalid response received from server.');
    }
  }

  static Future<List<Map<String, dynamic>>> fetchExploreNotes({
    required String token,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/notes/explore'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      print('Explore Notes Status: ${response.statusCode}');
      print('Explore Notes Response: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        return List<Map<String, dynamic>>.from(data['notes']);
      }

      throw Exception(data['message'] ?? 'Failed to fetch campus notes.');
    } on SocketException {
      throw Exception('Unable to connect to Campusly server.');
    } on FormatException {
      throw Exception('Invalid response received from server.');
    }
  }


  static Future<String> getNoteViewUrl({
    required String token,
    required String noteId,
}) async {
    try{
      final response = await http.get(
        Uri.parse('$baseUrl/notes/$noteId/view'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );
      print('Note View Status: ${response.statusCode}');
      print('Note View Response: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        return data['url'].toString();
      }
      throw Exception(
        data['message'] ?? 'Unable to open this note.',
      );
    } on SocketException {
      throw Exception('Unable to connect to Campusly server.');
    } on FormatException {
      throw Exception('Invalid response received from server.');
    }
  }
}

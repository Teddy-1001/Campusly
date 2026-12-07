import 'dart:convert';

import 'package:campusly/config/api_config.dart';
import 'package:campusly/models/event_model.dart';
import 'package:http/http.dart' as http;

class EventService {
  // static const String baseUrl =
      // 'http://10.0.2.2:3200/api';

  // GET APPROVED EVENTS
  static Future<List<EventModel>> getEvents({
    String? category,
    String? search,
  }) async {
    final uri = Uri.parse('$baseUrl/events').replace(
      queryParameters: {
        if (category != null && category != 'All')
          'category': category,
        if (search != null && search.isNotEmpty)
          'search': search,
      },
    );

    try {
      final response = await http.get(uri);

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 &&
          data['success'] == true) {
        return (data['events'] as List)
            .map(
              (event) => EventModel.fromJson(event),
        )
            .toList();
      }

      throw Exception(
        data['message'] ?? 'Unable to load events',
      );
    } catch (error) {
      if (error is Exception) {
        rethrow;
      }

      throw Exception('Unable to connect to Campusly server');
    }
  }

  // CREATE EVENT
  static Future<Map<String, dynamic>> createEvent({
    required String title,
    required String description,
    required String category,
    required String eventDate,
    required String venue,
    required String organizerName,
    required String token,
    String? posterUrl,
    String? organizerContact,
    String? registrationLink,
    double entryFee = 0,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/events'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'title': title.trim(),
          'description': description.trim(),
          'category': category,
          'eventDate': eventDate,
          'venue': venue.trim(),
          'organizerName': organizerName.trim(),
          'posterUrl': posterUrl,
          'organizerContact':
          organizerContact?.trim(),
          'registrationLink':
          registrationLink?.trim(),
          'entryFee': entryFee,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 &&
          data['success'] == true) {
        return data;
      }

      throw Exception(
        data['message'] ?? 'Unable to submit event',
      );
    } catch (error) {
      if (error is Exception) {
        rethrow;
      }

      throw Exception(
        'Unable to connect to Campusly server',
      );
    }
  }

  // GET EVENTS CREATED BY CURRENT USER
  static Future<List<EventModel>> getMyEvents({
    required String token,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/events/my-events'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 &&
          data['success'] == true) {
        return (data['events'] as List)
            .map(
              (event) => EventModel.fromJson(event),
        )
            .toList();
      }

      throw Exception(
        data['message'] ?? 'Unable to load your events',
      );
    } catch (error) {
      if (error is Exception) {
        rethrow;
      }

      throw Exception(
        'Unable to connect to Campusly server',
      );
    }
  }
}
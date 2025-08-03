import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class SearchService {
  static const String baseUrl = 'http://localhost:5000/api';

  /// Search discussions or events by query string
  /// Returns List<Map<String, String>> or throws Exception
  static Future<List<Map<String, String>>> search(String query) async {
    final token = await AuthService.getToken();
    if (token == null) {
      throw Exception('User is not authenticated');
    }

    final url = Uri.parse('$baseUrl/search?q=${Uri.encodeQueryComponent(query)}');

    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map<Map<String, String>>((item) {
        return {
          '_id': item['_id']?.toString() ?? '',
          'title': (item['title'] ?? '').toString(),
          'description': (item['description'] ?? '').toString(),
          'date': (item['date'] ?? '').toString(),
          'duration': (item['duration'] ?? '').toString(),
        };
      }).toList();
    } else if (response.statusCode == 401) {
      throw Exception('Unauthorized. Please log in again.');
    } else {
      throw Exception('Failed to perform search');
    }
  }
}

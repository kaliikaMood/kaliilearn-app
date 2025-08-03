import 'dart:convert';
import 'package:http/http.dart' as http;
import './auth_service.dart';

class ProfileService {
  final String _baseUrl = 'http://localhost:5000/api';

  Future<Map<String, dynamic>?> fetchProfile() async {
    final url = Uri.parse('$_baseUrl/profile');
    try {
      final token = await AuthService.getToken(); // get the saved token
      if (token == null) {
        print('No auth token found');
        return null;
      }

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',  // pass the token here
        },
      );

      if (response.statusCode == 200) {
        print('Profile response body: ${response.body}');
        final decoded = json.decode(response.body);

        // If profile data is nested in a "data" field, return that; otherwise return full decoded map
        if (decoded is Map<String, dynamic> && decoded.containsKey('data')) {
          final data = decoded['data'];
          if (data is Map<String, dynamic>) {
            return data;
          } else {
            print('Unexpected "data" field format in profile response.');
            return null;
          }
        }

        return decoded;
      } else {
        print('Failed to load profile: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Error fetching profile: $e');
      return null;
    }
  }

  Future<bool> updateProfile(Map<String, dynamic> data) async {
    final url = Uri.parse('$_baseUrl/profile');
    try {
      final token = await AuthService.getToken();
      if (token == null) {
        print('No auth token found');
        return false;
      }

      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(data),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error updating profile: $e');
      return false;
    }
  }
}

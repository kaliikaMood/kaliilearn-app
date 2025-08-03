import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AccountService {
  static const String _baseUrl = 'http://localhost:5000/api';

  // Helper method to get headers with auth token
  Future<Map<String, String>> _getHeaders() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');

    if (token == null) {
      throw Exception('User not authenticated');
    }

    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final url = Uri.parse('$_baseUrl/change-password');

    final headers = await _getHeaders();

    final response = await http.post(
      url,
      headers: headers,
      body: jsonEncode({
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      }),
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      throw Exception('Failed to change password');
    }
  }

  Future<bool> disableAccount() async {
    final url = Uri.parse('$_baseUrl/disable-account');

    final headers = await _getHeaders();

    final response = await http.post(
      url,
      headers: headers,
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      throw Exception('Failed to disable account');
    }
  }

  Future<bool> deleteAccount() async {
    final url = Uri.parse('$_baseUrl/delete-account');

    final headers = await _getHeaders();

    final response = await http.delete(
      url,
      headers: headers,
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      throw Exception('Failed to delete account');
    }
  }

  Future<bool> resetAccount() async {
    final url = Uri.parse('$_baseUrl/reset-account');

    final headers = await _getHeaders();

    final response = await http.post(
      url,
      headers: headers,
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      throw Exception('Failed to reset account');
    }
  }

  // --- MFA Methods ---

  Future<Map<String, dynamic>> getMFASettings() async {
    final url = Uri.parse('$_baseUrl/mfa-settings');

    final headers = await _getHeaders();

    final response = await http.get(
      url,
      headers: headers,
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to fetch MFA settings');
    }
  }

  Future<bool> updateMFASettings({
    required bool enabled,
    required String method,
  }) async {
    final url = Uri.parse('$_baseUrl/mfa-settings');

    final headers = await _getHeaders();

    final response = await http.put(
      url,
      headers: headers,
      body: jsonEncode({
        'enabled': enabled,
        'method': method,
      }),
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      throw Exception('Failed to update MFA settings');
    }
  }
}

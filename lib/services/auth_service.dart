import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:geolocator/geolocator.dart';

class AuthService {
  static String baseUrl = "http://localhost:5000/api"; // Update for prod

  /// Get device info string like "Google Pixel 4"
  static Future<String> getDeviceInfo() async {
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();

    try {
      final androidInfo = await deviceInfo.androidInfo;
      if (androidInfo != null) {
        return '${androidInfo.manufacturer} ${androidInfo.model}';
      }
    } catch (_) {}

    try {
      final iosInfo = await deviceInfo.iosInfo;
      if (iosInfo != null) {
        return '${iosInfo.utsname.machine}';
      }
    } catch (_) {}

    return 'Unknown device';
  }

  /// Get current location as "lat, lng"
  static Future<String> getLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return 'Location services disabled';
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return 'Location permission denied';
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return 'Location permission permanently denied';
    }

    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);

    return '${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}';
  }

  /// Login user by email or username + sends device & location info to backend
  /// Returns null on success, or error message string on failure
  static Future<String?> login(String identifier, String password) async {
    final url = Uri.parse("$baseUrl/auth/login");

    final deviceInfo = await getDeviceInfo();
    final location = await getLocation();

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "identifier": identifier,
        "password": password,
        "deviceInfo": deviceInfo,
        "location": location,
      }),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString("token", data["token"]);
      return null; // success
    } else {
      try {
        final data = json.decode(response.body);
        if (data['msg'] != null) {
          return data['msg']; // backend error message
        }
      } catch (_) {}
      return "Login failed. Please check credentials"; // fallback error message
    }
  }

  /// Register user and return userId (for verification)
  static Future<String?> register(
    String firstName,
    String lastName,
    String username,
    String email,
    String password,
  ) async {
    final url = Uri.parse("$baseUrl/auth/register");

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "firstName": firstName,
        "lastName": lastName,
        "username": username,
        "email": email,
        "password": password,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["userId"];
    }

    return null;
  }

  /// Verify email using 8-digit code, sending device info
  static Future<bool> verifyEmail(String userId, String code) async {
    final url = Uri.parse("$baseUrl/auth/verify");

    final deviceInfo = await getDeviceInfo();

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "userId": userId,
        "code": code,
        "deviceInfo": deviceInfo,
      }),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString("token", data["token"]);
      return true;
    }

    return false;
  }

  /// Resend verification code
  static Future<bool> resendVerificationCode(String email) async {
    final url = Uri.parse("$baseUrl/auth/resend-verification");

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"email": email}),
    );

    return response.statusCode == 200;
  }

  /// Logout
  static Future<void> logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove("token");
  }

  /// Get saved token
  static Future<String?> getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString("token");
  }
}

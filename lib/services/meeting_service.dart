import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class MeetingService {
  static const String baseUrl = 'http://localhost:5000/api/meetings';

  static String? currentMeetingId;
  static String? currentUserId;
  static String? currentUserName;
  static bool isHost = false;

  static void setCurrentMeeting({
    required String meetingId,
    required String userId,
    required String userName,
    required bool host,
  }) {
    currentMeetingId = meetingId;
    currentUserId = userId;
    currentUserName = userName;
    isHost = host;
  }

  static Future<Map<String, dynamic>> createMeeting({
    required String title,
    required String description,
    required String date,
    required int duration,
    required String hostId,
  }) async {
    print('[MeetingService] createMeeting called with title=$title, hostId=$hostId');
    final token = await AuthService.getToken();
    print('[MeetingService] Retrieved token: ${token != null}');
    if (token == null) {
      throw Exception('User not authenticated. No token found.');
    }

    final url = Uri.parse(baseUrl);
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'title': title,
        'description': description,
        'date': date,
        'duration': duration,
        'hostId': hostId,
      }),
    );

    if (response.statusCode == 201) {
      final meetingData = jsonDecode(response.body);
      return meetingData;
    } else {
      throw Exception('Failed to create meeting: ${response.statusCode} ${response.body}');
    }
  }

  static Future<List<Map<String, dynamic>>> getAllMeetings() async {
    final token = await AuthService.getToken();
    if (token == null) {
      throw Exception('User not authenticated. No token found.');
    }

    final url = Uri.parse(baseUrl);
    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Failed to load meetings: ${response.statusCode} ${response.body}');
    }
  }

  static Future<void> startMeeting(String meetingId) async {
    print('[MeetingService] startMeeting called for meetingId=$meetingId');
    final token = await AuthService.getToken();
    print('[MeetingService] Retrieved token: ${token != null}');
    if (token == null) {
      throw Exception('User not authenticated. No token found.');
    }

    final url = Uri.parse('$baseUrl/$meetingId/start');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to start meeting: ${response.statusCode} ${response.body}');
    }
  }

  static Future<bool> isMeetingStarted(String meetingId) async {
    final token = await AuthService.getToken();
    if (token == null) {
      throw Exception('User not authenticated. No token found.');
    }

    final url = Uri.parse('$baseUrl/$meetingId');
    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      bool started = data['hasStarted'] == true;
      print('[MeetingService] Meeting started: $started');
      return started;
    } else {
      throw Exception('Failed to fetch meeting status: ${response.statusCode} ${response.body}');
    }
  }

  static Future<String> joinMeeting({
    required String meetingId,
    required String userId,
    required String userName,
    required bool isHost,
  }) async {
    final token = await AuthService.getToken();
    if (token == null) {
      throw Exception('User not authenticated.');
    }

    final url = Uri.parse('$baseUrl/$meetingId/join');
    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'userId': userId,
        'userName': userName,
        'isHost': isHost,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      String status = data['status'];
      print('[MeetingService] Join status: $status');

      setCurrentMeeting(
        meetingId: meetingId,
        userId: userId,
        userName: userName,
        host: isHost,
      );

      return status;
    } else {
      final errMsg = jsonDecode(response.body)['message'];
      throw Exception('Failed to join meeting: $errMsg');
    }
  }

  static Future<void> leaveMeeting({
    required String meetingId,
    required String userId,
  }) async {
    print('[MeetingService] leaveMeeting called for meetingId=$meetingId, userId=$userId');
    final token = await AuthService.getToken();
    if (token == null) {
      throw Exception('User not authenticated.');
    }

    final url = Uri.parse('$baseUrl/$meetingId/leave');
    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'userId': userId,
      }),
    );

    if (response.statusCode != 200) {
      final errMsg = jsonDecode(response.body)['message'];
      print('[MeetingService] Leave failed: $errMsg');
      throw Exception('Failed to leave meeting: $errMsg');
    }
  }

  static Future<void> endMeeting(String meetingId) async {
    print('[MeetingService] endMeeting called for meetingId=$meetingId');
    final token = await AuthService.getToken();
    if (token == null) {
      throw Exception('User not authenticated.');
    }

    final url = Uri.parse('$baseUrl/$meetingId/end');
    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to end meeting');
    }
  }

  static Future<String> getParticipantStatus(String meetingId, String userId) async {
    final token = await AuthService.getToken();
    if (token == null) {
      throw Exception('User not authenticated.');
    }

    final url = Uri.parse('$baseUrl/$meetingId/participant/$userId/status');
    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final status = data['status'];
      return status;
    } else {
      throw Exception('Failed to fetch participant status');
    }
  }

  static Future<void> approveUser(String meetingId, String userId) async {
    final token = await AuthService.getToken();
    if (token == null) {
      throw Exception('User not authenticated.');
    }

    final url = Uri.parse('$baseUrl/$meetingId/approveUser');
    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'userId': userId}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to approve user');
    }
  }

  static Future<void> rejectUser(String meetingId, String userId) async {
    final token = await AuthService.getToken();
    if (token == null) {
      throw Exception('User not authenticated.');
    }

    final url = Uri.parse('$baseUrl/$meetingId/rejectUser');
    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'userId': userId}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to reject user');
    }
  }

  static Future<void> toggleWaitingRoom(String meetingId, bool isOpen) async {
    final token = await AuthService.getToken();
    if (token == null) {
      throw Exception('User not authenticated.');
    }

    final url = Uri.parse('$baseUrl/$meetingId/waitingRoom');
    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'isOpen': isOpen}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to toggle waiting room');
    }
  }
}

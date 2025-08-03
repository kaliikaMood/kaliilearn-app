import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class MeetingService {
  static const String baseUrl = 'http://localhost:5000/api/meetings';

  // --- New shared current meeting context ---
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
    print('[MeetingService] Current meeting set: $meetingId, user: $userId, host: $host');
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
    print('[MeetingService] POST $url');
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

    print('[MeetingService] Response status: ${response.statusCode}');
    print('[MeetingService] Response body: ${response.body}');
    if (response.statusCode == 201) {
      final meetingData = jsonDecode(response.body);
      // Optionally set current meeting context here if desired
      // setCurrentMeeting(
      //   meetingId: meetingData['id'],
      //   userId: hostId,
      //   userName: '', // set if available
      //   host: true,
      // );
      return meetingData;
    } else {
      throw Exception('Failed to create meeting: ${response.statusCode} ${response.body}');
    }
  }

  static Future<List<Map<String, dynamic>>> getAllMeetings() async {
    print('[MeetingService] getAllMeetings called');
    final token = await AuthService.getToken();
    print('[MeetingService] Retrieved token: ${token != null}');
    if (token == null) {
      throw Exception('User not authenticated. No token found.');
    }

    final url = Uri.parse(baseUrl);
    print('[MeetingService] GET $url');
    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    print('[MeetingService] Response status: ${response.statusCode}');
    print('[MeetingService] Response body: ${response.body}');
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
    print('[MeetingService] POST $url');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    print('[MeetingService] Response status: ${response.statusCode}');
    print('[MeetingService] Response body: ${response.body}');
    if (response.statusCode != 200) {
      throw Exception('Failed to start meeting: ${response.statusCode} ${response.body}');
    }
  }

  static Future<bool> isMeetingStarted(String meetingId) async {
    print('[MeetingService] isMeetingStarted called for meetingId=$meetingId');
    final token = await AuthService.getToken();
    print('[MeetingService] Retrieved token: ${token != null}');
    if (token == null) {
      throw Exception('User not authenticated. No token found.');
    }

    final url = Uri.parse('$baseUrl/$meetingId');
    print('[MeetingService] GET $url');
    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    print('[MeetingService] Response status: ${response.statusCode}');
    print('[MeetingService] Response body: ${response.body}');
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      bool started = data['hasStarted'] == true;
      print('[MeetingService] Meeting started: $started');
      return started;
    } else {
      throw Exception('Failed to fetch meeting status: ${response.statusCode} ${response.body}');
    }
  }

  /// ✅ Join meeting and receive participant status (joined, waiting, host-waiting)
  static Future<String> joinMeeting({
    required String meetingId,
    required String userId,
    required String userName,
    required bool isHost,
  }) async {
    print('[MeetingService] joinMeeting called for meetingId=$meetingId, userId=$userId, isHost=$isHost');
    final token = await AuthService.getToken();
    print('[MeetingService] Retrieved token: ${token != null}');
    if (token == null) {
      throw Exception('User not authenticated.');
    }

    // Note: backend route is "/:id/join"
    final url = Uri.parse('$baseUrl/$meetingId/join');
    print('[MeetingService] POST $url');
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

    print('[MeetingService] Response status: ${response.statusCode}');
    print('[MeetingService] Response body: ${response.body}');
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      String status = data['status'];
      print('[MeetingService] Join status: $status');

      // Set current meeting context here on successful join
      setCurrentMeeting(
        meetingId: meetingId,
        userId: userId,
        userName: userName,
        host: isHost,
      );

      return status; // "joined", "waiting", or "host-waiting"
    } else {
      final errMsg = jsonDecode(response.body)['message'];
      print('[MeetingService] Join failed: $errMsg');
      throw Exception('Failed to join meeting: $errMsg');
    }
  }

  /// ✅ Leave meeting
  static Future<void> leaveMeeting({
    required String meetingId,
    required String userId,
  }) async {
    print('[MeetingService] leaveMeeting called for meetingId=$meetingId, userId=$userId');
    final token = await AuthService.getToken();
    print('[MeetingService] Retrieved token: ${token != null}');
    if (token == null) {
      throw Exception('User not authenticated.');
    }

    final url = Uri.parse('$baseUrl/$meetingId/leave');
    print('[MeetingService] POST $url');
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

    print('[MeetingService] Response status: ${response.statusCode}');
    print('[MeetingService] Response body: ${response.body}');
    if (response.statusCode != 200) {
      final errMsg = jsonDecode(response.body)['message'];
      print('[MeetingService] Leave failed: $errMsg');
      throw Exception('Failed to leave meeting: $errMsg');
    }
  }

  /// ✅ End meeting (host only)
  static Future<void> endMeeting(String meetingId) async {
    print('[MeetingService] endMeeting called for meetingId=$meetingId');
    final token = await AuthService.getToken();
    print('[MeetingService] Retrieved token: ${token != null}');
    if (token == null) {
      throw Exception('User not authenticated.');
    }

    final url = Uri.parse('$baseUrl/$meetingId/end');
    print('[MeetingService] POST $url');
    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    print('[MeetingService] Response status: ${response.statusCode}');
    print('[MeetingService] Response body: ${response.body}');
    if (response.statusCode != 200) {
      throw Exception('Failed to end meeting');
    }
  }

  /// ✅ Get participant status ("host", "joined", "waiting")
  static Future<String> getParticipantStatus(String meetingId, String userId) async {
    print('[MeetingService] getParticipantStatus called for meetingId=$meetingId, userId=$userId');
    final token = await AuthService.getToken();
    print('[MeetingService] Retrieved token: ${token != null}');
    if (token == null) {
      throw Exception('User not authenticated.');
    }

    final url = Uri.parse('$baseUrl/$meetingId/participant/$userId/status');
    print('[MeetingService] GET $url');
    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    print('[MeetingService] Response status: ${response.statusCode}');
    print('[MeetingService] Response body: ${response.body}');
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final status = data['status'];
      print('[MeetingService] Participant status: $status');
      return status; // "host", "joined", "waiting"
    } else {
      throw Exception('Failed to fetch participant status');
    }
  }

  /// ✅ Approve user waiting in lobby (host only)
  static Future<void> approveUser(String meetingId, String userId) async {
    print('[MeetingService] approveUser called for meetingId=$meetingId, userId=$userId');
    final token = await AuthService.getToken();
    print('[MeetingService] Retrieved token: ${token != null}');
    if (token == null) {
      throw Exception('User not authenticated.');
    }

    final url = Uri.parse('$baseUrl/$meetingId/approveUser');
    print('[MeetingService] POST $url');
    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'userId': userId}),
    );

    print('[MeetingService] Response status: ${response.statusCode}');
    print('[MeetingService] Response body: ${response.body}');
    if (response.statusCode != 200) {
      throw Exception('Failed to approve user');
    }
  }

  /// ✅ Reject user waiting in lobby (host only)
  static Future<void> rejectUser(String meetingId, String userId) async {
    print('[MeetingService] rejectUser called for meetingId=$meetingId, userId=$userId');
    final token = await AuthService.getToken();
    print('[MeetingService] Retrieved token: ${token != null}');
    if (token == null) {
      throw Exception('User not authenticated.');
    }

    final url = Uri.parse('$baseUrl/$meetingId/rejectUser');
    print('[MeetingService] POST $url');
    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'userId': userId}),
    );

    print('[MeetingService] Response status: ${response.statusCode}');
    print('[MeetingService] Response body: ${response.body}');
    if (response.statusCode != 200) {
      throw Exception('Failed to reject user');
    }
  }

  /// ✅ Toggle waiting room open/close (host only)
  static Future<void> toggleWaitingRoom(String meetingId, bool isOpen) async {
    print('[MeetingService] toggleWaitingRoom called for meetingId=$meetingId, isOpen=$isOpen');
    final token = await AuthService.getToken();
    print('[MeetingService] Retrieved token: ${token != null}');
    if (token == null) {
      throw Exception('User not authenticated.');
    }

    final url = Uri.parse('$baseUrl/$meetingId/waitingRoom');
    print('[MeetingService] POST $url');
    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'isOpen': isOpen}),
    );

    print('[MeetingService] Response status: ${response.statusCode}');
    print('[MeetingService] Response body: ${response.body}');
    if (response.statusCode != 200) {
      throw Exception('Failed to toggle waiting room');
    }
  }
}

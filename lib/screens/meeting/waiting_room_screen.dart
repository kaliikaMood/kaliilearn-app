import 'dart:async';
import 'package:flutter/material.dart';
import '../../components/kl_colors.dart';
import '../../services/meeting_service.dart';
import '../../widgets/kl_app_bar.dart';

class WaitingRoomScreen extends StatefulWidget {
  const WaitingRoomScreen({super.key});

  @override
  State<WaitingRoomScreen> createState() => _WaitingRoomScreenState();
}

class _WaitingRoomScreenState extends State<WaitingRoomScreen> {
  late String meetingId;
  late String userName;
  late String userId;

  Timer? _pollingTimer;
  bool _checkingStatus = false;
  bool _hasLeft = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

    print('[WaitingRoomScreen] didChangeDependencies args: $args');

    if (args == null || args['meetingId'] == null || args['userId'] == null || args['userName'] == null) {
      print('[WaitingRoomScreen] Missing required arguments, popping screen.');
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Missing meeting info')));
      Navigator.pop(context);
      return;
    }

    meetingId = args['meetingId'];
    userName = args['userName'];
    userId = args['userId'];

    print('[WaitingRoomScreen] Initialized with meetingId=$meetingId, userName=$userName, userId=$userId');

    _startPolling();
  }

  void _startPolling() {
    print('[WaitingRoomScreen] Starting polling for participant status...');
    _pollingTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!_checkingStatus) {
        print('[WaitingRoomScreen] Polling timer tick - checking participant status...');
        _checkParticipantStatus();
      } else {
        print('[WaitingRoomScreen] Polling skipped because a check is already in progress.');
      }
    });
  }

  Future<void> _checkParticipantStatus() async {
    _checkingStatus = true;

    try {
      print('[WaitingRoomScreen] Fetching participant status for userId=$userId in meetingId=$meetingId');
      final status = await MeetingService.getParticipantStatus(meetingId, userId);
      print('[WaitingRoomScreen] Participant status received: $status');

      if (_hasLeft) {
        print('[WaitingRoomScreen] User has left, ignoring status update.');
        return;
      }

      // Updated status check - status is a String
      if (status == 'denied') {
        print('[WaitingRoomScreen] Access denied by host.');
        _showDeniedDialog();
      } else if (status == 'approved' || status == 'joined') {
        print('[WaitingRoomScreen] Access approved by host. Navigating to meeting screen.');
        _pollingTimer?.cancel();
        if (!_hasLeft) {
          Navigator.pushReplacementNamed(context, '/meeting', arguments: {
            'meetingId': meetingId,
            'userName': userName,
            'isHost': false,
          });
        }
      } else {
        print('[WaitingRoomScreen] Participant not yet approved or denied.');
      }
    } catch (e, stacktrace) {
      print('[WaitingRoomScreen] Polling error: $e');
      print(stacktrace);
      // Optional: show error UI or retry logic
    } finally {
      _checkingStatus = false;
      print('[WaitingRoomScreen] Participant status check completed.');
    }
  }

  void _showDeniedDialog() {
    if (_hasLeft) {
      print('[WaitingRoomScreen] User already left, not showing denied dialog.');
      return;
    }

    print('[WaitingRoomScreen] Showing access denied dialog.');
    _pollingTimer?.cancel();
    _hasLeft = true;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Access Denied'),
        content: const Text('The host has denied your request to join the meeting.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Go back to join screen
              print('[WaitingRoomScreen] User acknowledged access denied and returned to join screen.');
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    print('[WaitingRoomScreen] Disposing screen, cancelling polling timer.');
    _hasLeft = true;
    _pollingTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    print('[WaitingRoomScreen] Building UI.');
    return Scaffold(
      appBar: const KLAppBar(title: 'Waiting Room'),
      backgroundColor: KLColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 20),
            Text(
              'Waiting for host approval...',
              style: TextStyle(fontSize: 18, color: KLColors.text),
            ),
            const SizedBox(height: 8),
            const Text('This may take a few moments.'),
          ],
        ),
      ),
    );
  }
}

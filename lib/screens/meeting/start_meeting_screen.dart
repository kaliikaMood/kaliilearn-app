import 'package:flutter/material.dart';
import '../../components/kl_button.dart';
import '../../components/kl_colors.dart';
import '../../widgets/kl_app_bar.dart';
import '../../services/meeting_service.dart';

class StartMeetingScreen extends StatefulWidget {
  const StartMeetingScreen({super.key});

  @override
  State<StartMeetingScreen> createState() => _StartMeetingScreenState();
}

class _StartMeetingScreenState extends State<StartMeetingScreen> {
  bool _isStarting = false;

  late String meetingId;
  late String userName;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

    if (args != null) {
      meetingId = args['meetingId'] ?? '';
      userName = args['userName'] ?? '';
    } else {
      meetingId = '';
      userName = '';
    }
  }

  Future<void> _startMeeting() async {
    setState(() {
      _isStarting = true;
    });

    try {
      await MeetingService.startMeeting(meetingId);

      // Navigate to live meeting screen after starting
      Navigator.pushReplacementNamed(context, '/meeting', arguments: {
        'meetingId': meetingId,
        'userName': userName,
        'isHost': true,
      });
    } catch (e) {
      setState(() {
        _isStarting = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to start meeting: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KLColors.background,
      appBar: const KLAppBar(title: 'Start Meeting'),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Meeting ID: $meetingId',
              style: TextStyle(
                fontSize: 18,
                color: KLColors.text,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            _isStarting
                ? const CircularProgressIndicator()
                : KLButton(
                    label: 'Start Meeting',
                    onPressed: _startMeeting,
                  ),
          ],
        ),
      ),
    );
  }
}

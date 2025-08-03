import 'package:flutter/material.dart';
import '../../components/kl_button.dart';
import '../../components/kl_colors.dart';
import '../../widgets/kl_app_bar.dart';
import '../../services/profile_service.dart';
import '../../services/meeting_service.dart';

class JoinMeetingScreen extends StatefulWidget {
  const JoinMeetingScreen({super.key});

  @override
  State<JoinMeetingScreen> createState() => _JoinMeetingScreenState();
}

class _JoinMeetingScreenState extends State<JoinMeetingScreen> {
  final TextEditingController _meetingIdController = TextEditingController();
  final TextEditingController _userNameController = TextEditingController();

  bool _isMeetingIdReadOnly = false;
  Map<String, dynamic>? _profileData;
  bool _loadingProfile = true;
  bool _isHost = false;
  bool _joining = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

    print('[JoinMeetingScreen] didChangeDependencies args: $args');

    if (args != null && args['meetingId'] != null) {
      _meetingIdController.text = args['meetingId'];
      _isMeetingIdReadOnly = true;
      print('[JoinMeetingScreen] Meeting ID prefilled and set to read-only: ${args['meetingId']}');
    } else {
      _isMeetingIdReadOnly = false;
      print('[JoinMeetingScreen] Meeting ID is editable');
    }

    if (_loadingProfile) {
      print('[JoinMeetingScreen] Fetching user profile...');
      _fetchProfile();
    }
  }

  Future<void> _fetchProfile() async {
    try {
      final profileService = ProfileService();
      final profile = await profileService.fetchProfile();
      print('[JoinMeetingScreen] Profile fetched: $profile');
      if (profile != null) {
        setState(() {
          _profileData = profile;
          if (_userNameController.text.isEmpty) {
            _userNameController.text = profile['name'] ?? '';
          }
          _loadingProfile = false;
        });
      } else {
        print('[JoinMeetingScreen] Profile fetch returned null');
        setState(() {
          _loadingProfile = false;
        });
      }
    } catch (e) {
      print('[JoinMeetingScreen] Error fetching profile: $e');
      setState(() {
        _loadingProfile = false;
      });
    }
  }

  Future<void> _joinMeeting() async {
    if (_joining) {
      print('[JoinMeetingScreen] Already joining, ignoring repeated tap.');
      return;
    }

    final meetingId = _meetingIdController.text.trim();
    final userName = _userNameController.text.trim();

    print('[JoinMeetingScreen] Attempting to join meeting with meetingId="$meetingId", userName="$userName", isHost=$_isHost');

    if (meetingId.isEmpty || userName.isEmpty) {
      print('[JoinMeetingScreen] Meeting ID or User Name is empty, aborting join.');
      return;
    }

    setState(() {
      _joining = true;
    });

    try {
      final userId = _profileData?['id'];
      print('[JoinMeetingScreen] Current user ID: $userId');
      if (userId == null) {
        throw Exception('User ID missing from profile.');
      }

      print('[JoinMeetingScreen] Checking if meeting has started...');
      final bool isStarted = await MeetingService.isMeetingStarted(meetingId);
      print('[JoinMeetingScreen] Meeting started status: $isStarted');

      if (_isHost) {
        if (isStarted) {
          print('[JoinMeetingScreen] Host joining ongoing meeting.');
          Navigator.pushNamed(context, '/meeting', arguments: {
            'meetingId': meetingId,
            'userName': userName,
            'isHost': true,
          });
        } else {
          print('[JoinMeetingScreen] Host redirecting to start meeting screen.');
          Navigator.pushNamed(context, '/start-meeting', arguments: {
            'meetingId': meetingId,
            'userName': userName,
          });
        }
      } else {
        if (isStarted) {
          print('[JoinMeetingScreen] Participant checking approval status...');
          final status = await MeetingService.getParticipantStatus(meetingId, userId);
          print('[JoinMeetingScreen] Participant status: $status');

          if (status == 'denied') {
            print('[JoinMeetingScreen] Participant access denied.');
            _showDeniedDialog();
          } else if (status == 'approved' || status == 'joined') {
            print('[JoinMeetingScreen] Participant approved. Joining meeting.');
            Navigator.pushNamed(context, '/meeting', arguments: {
              'meetingId': meetingId,
              'userName': userName,
              'isHost': false,
            });
          } else {
            print('[JoinMeetingScreen] Participant not approved yet. Redirecting to waiting room.');
            Navigator.pushNamed(context, '/waiting-room', arguments: {
              'meetingId': meetingId,
              'userName': userName,
              'userId': userId,
            });
          }
        } else {
          print('[JoinMeetingScreen] Meeting not started, redirecting participant to waiting room.');
          Navigator.pushNamed(context, '/waiting-room', arguments: {
            'meetingId': meetingId,
            'userName': userName,
            'userId': userId,
          });
        }
      }
    } catch (e, stacktrace) {
      print('[JoinMeetingScreen] Error joining meeting: $e');
      print(stacktrace);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to join meeting: $e')),
      );
    } finally {
      setState(() {
        _joining = false;
      });
      print('[JoinMeetingScreen] Join meeting process finished.');
    }
  }

  void _showDeniedDialog() {
    print('[JoinMeetingScreen] Showing access denied dialog.');
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Access Denied'),
        content: const Text('The host has denied your request to join this meeting.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Return to previous screen
              print('[JoinMeetingScreen] User acknowledged access denied and returned.');
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar() {
    if (_profileData == null) {
      print('[JoinMeetingScreen] No profile data available, showing default avatar.');
      return const CircleAvatar(
        radius: 40,
        backgroundColor: KLColors.muted,
        child: Icon(Icons.person, size: 40, color: Colors.white),
      );
    }

    final String? profilePicUrl = _profileData!['profilePictureUrl'];
    final String? name = _profileData!['name'];

    if (profilePicUrl != null && profilePicUrl.isNotEmpty) {
      print('[JoinMeetingScreen] Showing profile picture avatar.');
      return CircleAvatar(
        radius: 40,
        backgroundImage: NetworkImage(profilePicUrl),
      );
    }

    String initials = '';
    if (name != null && name.isNotEmpty) {
      final parts = name.trim().split(' ');
      if (parts.length > 1) {
        initials = parts[0][0] + parts[1][0];
      } else {
        initials = name.substring(0, 1);
      }
      initials = initials.toUpperCase();
    }

    print('[JoinMeetingScreen] Showing initials avatar: $initials');
    return CircleAvatar(
      radius: 40,
      backgroundColor: KLColors.primary,
      child: Text(
        initials,
        style: const TextStyle(fontSize: 32, color: Colors.white, fontWeight: FontWeight.bold),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KLColors.background,
      appBar: const KLAppBar(title: 'Join a Meeting'),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: _loadingProfile
            ? const Center(child: CircularProgressIndicator())
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildAvatar(),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _meetingIdController,
                    readOnly: _isMeetingIdReadOnly,
                    decoration: InputDecoration(
                      labelText: 'Meeting ID',
                      labelStyle: TextStyle(color: KLColors.muted),
                      enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: KLColors.muted),
                      ),
                      focusedBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: KLColors.primary),
                      ),
                    ),
                    style: TextStyle(color: KLColors.text),
                  ),
                  TextField(
                    controller: _userNameController,
                    decoration: InputDecoration(
                      labelText: 'Your Name',
                      labelStyle: TextStyle(color: KLColors.muted),
                      enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: KLColors.muted),
                      ),
                      focusedBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: KLColors.primary),
                      ),
                    ),
                    style: TextStyle(color: KLColors.text),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Checkbox(
                        value: _isHost,
                        onChanged: (value) {
                          setState(() {
                            _isHost = value ?? false;
                            print('[JoinMeetingScreen] Join as Host checkbox changed: $_isHost');
                          });
                        },
                      ),
                      const Text('Join as Host'),
                    ],
                  ),
                  const SizedBox(height: 20),
                  KLButton(
                    label: _joining ? 'Joining...' : 'Join',
                    onPressed: _joining ? () {} : _joinMeeting,
                  ),
                ],
              ),
      ),
    );
  }
}

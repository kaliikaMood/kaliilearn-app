import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'widgets/host_controls_widget.dart';
import 'widgets/waiting_room_widget.dart';

import '../../services/mediasoup_service.dart';

class MeetingScreen extends StatefulWidget {
  const MeetingScreen({super.key});

  @override
  State<MeetingScreen> createState() => _MeetingScreenState();
}

class _MeetingScreenState extends State<MeetingScreen> {
  final MediasoupService _mediasoupService = MediasoupService();
  final RTCVideoRenderer _localRenderer = RTCVideoRenderer();
  final Map<String, RTCVideoRenderer> _remoteRenderers = {};

  late String meetingId;
  late String userName;
  late bool isHost;

  bool isMicOn = true;
  bool isWaitingRoomOpen = true;
  List<Map<String, String>> waitingUsers = [];

  @override
  void initState() {
    super.initState();
    _localRenderer.initialize();

    _mediasoupService.onWaitingUsersUpdated = (users) {
      setState(() {
        waitingUsers = List<Map<String, String>>.from(users);
      });
    };

    _mediasoupService.onMeetingEnded = () {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Meeting Ended'),
          content: const Text('The host has ended the meeting.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _leaveMeeting();
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
    };
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    meetingId = args['meetingId'];
    userName = args['userName'];
    isHost = args['isHost'];

    _startMedia();
  }

  Future<void> _startMedia() async {
    await _mediasoupService.connect(userId: userName, userName: userName, isHost: isHost);
    await _mediasoupService.initLocalMedia();
    _localRenderer.srcObject = _mediasoupService.localStream;

    await _mediasoupService.createSendTransport();
    // Removed call to createRecvTransport since it doesn't exist in mediasoup_service.dart
  }

  void _toggleMic() {
    final audioTrack = _mediasoupService.localStream?.getAudioTracks().first;
    if (audioTrack != null) {
      audioTrack.enabled = !audioTrack.enabled;
      setState(() => isMicOn = audioTrack.enabled);
    }
  }

  void _muteAll() {
    print("Mute all users");
    _mediasoupService.muteAll();
  }

  void _toggleWaitingRoom() {
    setState(() => isWaitingRoomOpen = !isWaitingRoomOpen);
    _mediasoupService.toggleWaitingRoom(isWaitingRoomOpen);
  }

  void _endMeeting() {
    print("Ending meeting");
    _mediasoupService.endMeeting();
    _leaveMeeting();
  }

  void _approveUser(String userId) {
    print("Approved $userId");
    setState(() {
      waitingUsers.removeWhere((u) => u['userId'] == userId);
    });
    _mediasoupService.approveUser(userId);
  }

  void _rejectUser(String userId) {
    print("Rejected $userId");
    setState(() {
      waitingUsers.removeWhere((u) => u['userId'] == userId);
    });
    _mediasoupService.rejectUser(userId);
  }

  void _closeWaitingRoom() {
    setState(() {
      isWaitingRoomOpen = false;
    });
    _mediasoupService.toggleWaitingRoom(false);
  }

  void _leaveMeeting() {
    _mediasoupService.dispose();
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _localRenderer.dispose();
    for (final renderer in _remoteRenderers.values) {
      renderer.dispose();
    }
    _mediasoupService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final remoteVideos = _remoteRenderers.entries.map((entry) {
      return Container(
        width: 120,
        height: 160,
        margin: const EdgeInsets.all(4),
        child: RTCVideoView(entry.value, objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover),
      );
    }).toList();

    return Scaffold(
      appBar: AppBar(title: Text('Meeting - $meetingId')),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: Center(
                  child: RTCVideoView(_localRenderer, mirror: true),
                ),
              ),
              SizedBox(
                height: 180,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: remoteVideos,
                ),
              ),

              if (isHost)
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: HostControlsWidget(
                    onMuteAll: _muteAll,
                    onToggleWaitingRoom: _toggleWaitingRoom,
                    onEndMeeting: _endMeeting,
                    isWaitingRoomOpen: isWaitingRoomOpen,
                  ),
                ),

              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: Icon(isMicOn ? Icons.mic : Icons.mic_off),
                      onPressed: _toggleMic,
                    ),
                    const SizedBox(width: 24),
                    ElevatedButton(
                      onPressed: _leaveMeeting,
                      child: const Text('Leave'),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Overlay Waiting Room at top center if open and host, with transparent background
          if (isHost && isWaitingRoomOpen)
            Positioned(
              top: 20,
              left: 0,
              right: 0,
              child: Center(
                child: Material(
                  elevation: 10,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: MediaQuery.of(context).size.width * 0.85,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.85),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: WaitingRoomWidget(
                      users: waitingUsers,
                      onApprove: _approveUser,
                      onReject: _rejectUser,
                      onClose: _closeWaitingRoom,
                    ),
                  ),
                ),
              ),
            ),

          // Optional: A subtle dark overlay behind the waiting room to reduce distraction but keep transparency
          if (isHost && isWaitingRoomOpen)
            Positioned.fill(
              child: IgnorePointer(
                ignoring: true,
                child: Container(
                  color: Colors.black.withOpacity(0.1),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

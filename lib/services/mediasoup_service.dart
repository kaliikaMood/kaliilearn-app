import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'meeting_service.dart';

class MediasoupService {
  IO.Socket? _socket;
  final Map<String, RTCPeerConnection> _peerConnections = {};
  final Map<String, MediaStream> _remoteStreams = {};
  MediaStream? _localStream;

  // Callbacks
  Function(MediaStream stream)? onLocalStream;
  Function(String id, MediaStream stream)? onRemoteStream;
  Function(String id)? onParticipantLeft;

  // New Callbacks for waiting room and meeting end
  Function(List<Map<String, String>> waitingUsers)? onWaitingUsersUpdated;
  Function()? onMeetingEnded;

  MediaStream? get localStream => _localStream;

  /// Connects to the socket server and joins the meeting
  Future<void> connect({
    required String userId,
    required String userName,
    bool isHost = false,
  }) async {
    final meetingId = MeetingService.currentMeetingId;
    if (meetingId == null) {
      throw Exception('No current meeting set in MeetingService');
    }

    _socket = IO.io('http://localhost:5000', <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false,
      'reconnectionAttempts': 5,
    });

    _socket!.onConnect((_) {
      print('Socket connected');
      _socket!.emit('joinMeeting', {
        'meetingId': meetingId,
        'userId': userId,
        'userName': userName,
        'isHost': isHost,
      });
    });

    _socket!.on('userJoined', (data) {
      final socketId = data['socketId'];
      print('User joined with socketId: $socketId');
      _consumeFromProducer(socketId);
    });

    _socket!.on('userLeft', (data) {
      final socketId = data['socketId'];
      print('User left with socketId: $socketId');
      _remoteStreams.remove(socketId);
      _peerConnections[socketId]?.close();
      _peerConnections.remove(socketId);
      onParticipantLeft?.call(socketId);
    });

    _socket!.on('newProducer', (data) {
      final producerSocketId = data['socketId'];
      print('New producer from socketId: $producerSocketId');
      _consumeFromProducer(producerSocketId);
    });

    _socket!.on('waitingRoomUpdated', (data) {
      if (data is Map && data['waiting'] is List) {
        final waitingList = (data['waiting'] as List)
            .map<Map<String, String>>((item) => Map<String, String>.from(item))
            .toList();
        onWaitingUsersUpdated?.call(waitingList);
      }
    });

    _socket!.on('meetingEnded', (_) {
      print('Meeting ended');
      onMeetingEnded?.call();
      dispose();
    });

    _socket!.on('approved', (_) {
      print('You have been approved to join the meeting');
    });

    _socket!.on('rejected', (_) {
      print('You have been rejected from the meeting');
      dispose();
    });

    _socket!.connect();
  }

  /// Initialize local media stream (camera + mic)
  Future<void> initLocalMedia() async {
    final mediaConstraints = <String, dynamic>{
      'audio': true,
      'video': {'facingMode': 'user'},
    };

    _localStream = await navigator.mediaDevices.getUserMedia(mediaConstraints);
    onLocalStream?.call(_localStream!);
  }

  /// Creates a send transport (peer connection) and produces media to server
  Future<void> createSendTransport() async {
    if (_socket == null || _localStream == null) {
      print('Socket or localStream is null, cannot create send transport');
      return;
    }

    final meetingId = MeetingService.currentMeetingId;
    if (meetingId == null) {
      throw Exception('No current meeting set in MeetingService');
    }

    // Create peer connection for sending media
    final pc = await createPeerConnection({
      'iceServers': [
        {'urls': 'stun:stun.l.google.com:19302'}
      ]
    });

    // Add all tracks from local stream to this peer connection
    _localStream!.getTracks().forEach((track) {
      pc.addTrack(track, _localStream!);
    });

    pc.onIceCandidate = (candidate) {
      if (candidate != null) {
        _socket!.emit('transport-ice-candidate', {
          'candidate': candidate.toMap(),
          'meetingId': meetingId,
          // Optionally add transportId if you manage multiple transports
        });
      }
    };

    final offer = await pc.createOffer();
    await pc.setLocalDescription(offer);

    _socket!.emit('produce', {
      'meetingId': meetingId,
      'transportId': '', // Provide transportId from backend if needed
      'kind': 'video', // or 'audio', consider iterating over tracks for accuracy
      'rtpParameters': {}, // RTP parameters can be added if available
      'sdp': offer.sdp,
      'type': offer.type,
    }, (response) {
      if (response != null && response['id'] != null) {
        print('Producer created with id: ${response['id']}');
      }
    });

    _peerConnections['local'] = pc;
  }

  /// Consume media from a producer identified by producerSocketId
  Future<void> _consumeFromProducer(String producerSocketId) async {
    if (_socket == null) {
      print('Socket is null, cannot consume');
      return;
    }

    final meetingId = MeetingService.currentMeetingId;
    if (meetingId == null) {
      print('No current meeting set in MeetingService');
      return;
    }

    _socket!.emit('getProducers', {'meetingId': meetingId}, (producers) async {
      if (producers is List && producers.isNotEmpty) {
        final producer = producers.firstWhere(
          (p) => p['socketId'] == producerSocketId,
          orElse: () => null,
        );

        if (producer == null) {
          print('No producer found for socketId $producerSocketId');
          return;
        }

        final producerId = producer['producerId'];
        if (producerId == null) {
          print('ProducerId missing for socketId $producerSocketId');
          return;
        }

        // Create peer connection for consuming media
        final pc = await createPeerConnection({
          'iceServers': [
            {'urls': 'stun:stun.l.google.com:19302'}
          ]
        });

        pc.onTrack = (event) {
          if (event.track.kind == 'video' || event.track.kind == 'audio') {
            _remoteStreams[producerSocketId] = event.streams.first;
            onRemoteStream?.call(producerSocketId, event.streams.first);
          }
        };

        // Request server to create consumer
        _socket!.emit('consume', {
          'meetingId': meetingId,
          'producerId': producerId,
          'rtpCapabilities': {}, // Provide actual RTP capabilities here if needed
        }, (consumeResponse) async {
          if (consumeResponse != null && consumeResponse['id'] != null) {
            final sdp = consumeResponse['rtpParameters']?['sdp'] ?? '';
            if (sdp.isEmpty) {
              print('No SDP in consume response');
              return;
            }

            await pc.setRemoteDescription(RTCSessionDescription(sdp, 'offer'));
            final answer = await pc.createAnswer();
            await pc.setLocalDescription(answer);

            _socket!.emit('consume-answer', {
              'sdp': answer.sdp,
              'type': answer.type,
              'producerId': producerId,
              'meetingId': meetingId,
            });

            _peerConnections[producerSocketId] = pc;
          } else {
            print('Invalid consume response: $consumeResponse');
          }
        });
      }
    });
  }

  /// Toggles waiting room open/close
  void toggleWaitingRoom(bool open) {
    final meetingId = MeetingService.currentMeetingId;
    if (meetingId == null) return;
    _socket?.emit('toggleWaitingRoom', {'meetingId': meetingId, 'isOpen': open});
  }

  /// Ends the meeting
  void endMeeting() {
    final meetingId = MeetingService.currentMeetingId;
    if (meetingId == null) return;
    _socket?.emit('endmeeting', {'meetingId': meetingId});
  }

  /// Mutes all participants
  void muteAll() {
    _socket?.emit('muteAll', {});
  }

  /// Approve a user in waiting room
  void approveUser(String userId) {
    final meetingId = MeetingService.currentMeetingId;
    if (meetingId == null) return;
    _socket?.emit('approveUser', {'meetingId': meetingId, 'userId': userId});
  }

  /// Reject a user in waiting room
  void rejectUser(String userId) {
    final meetingId = MeetingService.currentMeetingId;
    if (meetingId == null) return;
    _socket?.emit('rejectUser', {'meetingId': meetingId, 'userId': userId});
  }

  /// Toggle local mic enabled/disabled
  void toggleMic(bool enabled) {
    _localStream?.getAudioTracks().forEach((track) {
      track.enabled = enabled;
    });
  }

  /// Clean up resources
  void dispose() {
    _localStream?.dispose();
    for (final pc in _peerConnections.values) {
      pc.close();
    }
    _peerConnections.clear();
    _remoteStreams.clear();
    _socket?.dispose();
    _socket = null;
  }
}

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

  Future<void> initLocalMedia() async {
    final mediaConstraints = <String, dynamic>{
      'audio': true,
      'video': {'facingMode': 'user'},
    };

    _localStream = await navigator.mediaDevices.getUserMedia(mediaConstraints);
    onLocalStream?.call(_localStream!);
  }

  Future<void> createSendTransport() async {
    if (_socket == null || _localStream == null) {
      print('Socket or localStream is null, cannot create send transport');
      return;
    }

    final meetingId = MeetingService.currentMeetingId;
    if (meetingId == null) {
      throw Exception('No current meeting set in MeetingService');
    }

    final pc = await createPeerConnection({
      'iceServers': [
        {'urls': 'stun:stun.l.google.com:19302'}
      ]
    });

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

    // Emit produce event with 2 args only
    _socket!.emit('produce', {
      'meetingId': meetingId,
      'transportId': '',
      'kind': 'video',
      'rtpParameters': {},
      'sdp': offer.sdp,
      'type': offer.type,
    });

    // Listen once for the produce response
    _socket!.once('produceResponse', (response) {
      if (response != null && response['id'] != null) {
        print('Producer created with id: ${response['id']}');
      }
    });

    _peerConnections['local'] = pc;
  }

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

    // Emit getProducers event
    _socket!.emit('getProducers', {'meetingId': meetingId});

    // Listen once for getProducers response
    _socket!.once('getProducersResponse', (producers) async {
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

        // Emit consume event
        _socket!.emit('consume', {
          'meetingId': meetingId,
          'producerId': producerId,
          'rtpCapabilities': {},
        });

        // Listen once for consume response
        _socket!.once('consumeResponse', (consumeResponse) async {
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

  void toggleWaitingRoom(bool open) {
    final meetingId = MeetingService.currentMeetingId;
    if (meetingId == null) return;
    _socket?.emit('toggleWaitingRoom', {'meetingId': meetingId, 'isOpen': open});
  }

  void endMeeting() {
    final meetingId = MeetingService.currentMeetingId;
    if (meetingId == null) return;
    _socket?.emit('endmeeting', {'meetingId': meetingId});
  }

  void muteAll() {
    _socket?.emit('muteAll', {});
  }

  void approveUser(String userId) {
    final meetingId = MeetingService.currentMeetingId;
    if (meetingId == null) return;
    _socket?.emit('approveUser', {'meetingId': meetingId, 'userId': userId});
  }

  void rejectUser(String userId) {
    final meetingId = MeetingService.currentMeetingId;
    if (meetingId == null) return;
    _socket?.emit('rejectUser', {'meetingId': meetingId, 'userId': userId});
  }

  void toggleMic(bool enabled) {
    _localStream?.getAudioTracks().forEach((track) {
      track.enabled = enabled;
    });
  }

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

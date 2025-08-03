import 'package:socket_io_client/socket_io_client.dart' as IO;

class SocketService {
  final IO.Socket _socket = IO.io(
    'http://localhost:5000',
    <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false,
    },
  );

  bool get isConnected => _socket.connected;

  void connect({required String userId}) {
    if (_socket.connected) {
      print('⚠️ Socket already connected.');
      return;
    }

    _socket.connect();

    _socket.onConnect((_) {
      print('✅ Connected to socket server');
      _socket.emit('register', {'userId': userId});
    });

    _socket.onDisconnect((_) => print('❌ Disconnected from server'));
    _socket.onConnectError((data) => print('⚠️ Connect error: $data'));
    _socket.onError((data) => print('🔥 Socket error: $data'));
  }

  void joinMeeting({
    required String meetingId,
    required String userId,
    required String userName,
    required bool isHost,
  }) {
    if (!isConnected) {
      print('Socket not connected. Call connect() first.');
      return;
    }

    _socket.emit('joinMeeting', {
      'meetingId': meetingId,
      'userId': userId,
      'userName': userName,
      'isHost': isHost,
    });
  }

  void disconnect() {
    if (_socket.connected) {
      _socket.disconnect();
    }
  }

  void dispose() {
    _socket.dispose();
  }
}

final socketService = SocketService();

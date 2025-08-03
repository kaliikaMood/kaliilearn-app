import 'package:socket_io_client/socket_io_client.dart' as IO;

IO.Socket initSocket() {
  return IO.io("http://localhost:5000", <String, dynamic>{
    'transports': ['websocket'],
    'autoConnect': false,
  });
}

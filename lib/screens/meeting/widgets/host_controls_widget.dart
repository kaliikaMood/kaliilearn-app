import 'package:flutter/material.dart';

class HostControlsWidget extends StatelessWidget {
  final VoidCallback onMuteAll;
  final VoidCallback onToggleWaitingRoom;
  final VoidCallback onEndMeeting;
  final bool isWaitingRoomOpen;

  const HostControlsWidget({
    Key? key,
    required this.onMuteAll,
    required this.onToggleWaitingRoom,
    required this.onEndMeeting,
    required this.isWaitingRoomOpen,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        ElevatedButton.icon(
          icon: const Icon(Icons.volume_off),
          label: const Text('Mute All'),
          onPressed: onMuteAll,
        ),
        ElevatedButton.icon(
          icon: Icon(isWaitingRoomOpen ? Icons.lock_open : Icons.lock),
          label: Text(isWaitingRoomOpen ? 'Close Waiting Room' : 'Open Waiting Room'),
          onPressed: onToggleWaitingRoom,
        ),
        ElevatedButton.icon(
          icon: const Icon(Icons.stop_circle_outlined),
          label: const Text('End Meeting'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
          ),
          onPressed: onEndMeeting,
        ),
      ],
    );
  }
}

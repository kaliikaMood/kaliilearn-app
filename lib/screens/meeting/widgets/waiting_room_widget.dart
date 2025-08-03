import 'package:flutter/material.dart';

class WaitingRoomWidget extends StatelessWidget {
  final List<Map<String, String>> users; // List of waiting users with userId and userName
  final void Function(String userId) onApprove;
  final void Function(String userId) onReject;
  final VoidCallback? onClose; // Added optional close callback

  const WaitingRoomWidget({
    Key? key,
    required this.users,
    required this.onApprove,
    required this.onReject,
    this.onClose,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (users.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (onClose != null)
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: onClose,
                  tooltip: 'Close',
                ),
              ),
            const Text('No users waiting to join.'),
          ],
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (onClose != null)
          Align(
            alignment: Alignment.topRight,
            child: IconButton(
              icon: const Icon(Icons.close),
              onPressed: onClose,
              tooltip: 'Close',
            ),
          ),
        const Text(
          'Waiting Room',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 150,
          child: ListView.separated(
            itemCount: users.length,
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: (context, index) {
              final user = users[index];
              final userName = user['userName'] ?? 'Unknown';
              final userId = user['userId'] ?? '';

              return ListTile(
                title: Text(userName),
                trailing: Wrap(
                  spacing: 8,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.check, color: Colors.green),
                      tooltip: 'Approve',
                      onPressed: () => onApprove(userId),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.red),
                      tooltip: 'Reject',
                      onPressed: () => onReject(userId),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

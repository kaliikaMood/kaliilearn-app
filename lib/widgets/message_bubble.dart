import 'package:flutter/material.dart';

class MessageBubble extends StatelessWidget {
  final String message;
  final bool isMe;
  final Map<String, int> reactions;
  final Function(String emoji) onReact;

  const MessageBubble({
    super.key,
    required this.message,
    required this.isMe,
    required this.reactions,
    required this.onReact,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
      child: Column(
        crossAxisAlignment:
            isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isMe ? Colors.deepPurple[100] : Colors.grey[200],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(message),
          ),
          if (reactions.isNotEmpty)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: reactions.entries.map((e) {
                return Padding(
                  padding: const EdgeInsets.only(right: 6, top: 4),
                  child: Text("${e.key} ${e.value}"),
                );
              }).toList(),
            ),
          Wrap(
            spacing: 8,
            children: ["👍", "❤️", "😂", "🎉"].map((emoji) {
              return GestureDetector(
                onTap: () => onReact(emoji),
                child: Text(emoji, style: const TextStyle(fontSize: 20)),
              );
            }).toList(),
          )
        ],
      ),
    );
  }
}

import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import '../../../components/kl_colors.dart';

class AvatarExpandedOverlay extends StatelessWidget {
  final Map<String, dynamic>? userData;
  final String? profileImagePath;
  final VoidCallback onClose;
  final VoidCallback onChangeImage;
  final VoidCallback onRemoveImage;

  const AvatarExpandedOverlay({
    super.key,
    required this.userData,
    required this.profileImagePath,
    required this.onClose,
    required this.onChangeImage,
    required this.onRemoveImage,
  });

  String getInitials(String name) {
    if (name.trim().isEmpty) return "";
    List<String> names = name.trim().split(" ");
    if (names.length >= 2) {
      return "${names[0][0]}${names[1][0]}".toUpperCase();
    } else if (names.isNotEmpty) {
      return names[0][0].toUpperCase();
    }
    return "";
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: GestureDetector(
        onTap: onClose,
        child: Container(
          color: Colors.black54,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                profileImagePath != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: kIsWeb
                            ? Image.network(
                                profileImagePath!,
                                width: 200,
                                height: 200,
                                fit: BoxFit.cover,
                              )
                            : Image.file(
                                File(profileImagePath!),
                                width: 200,
                                height: 200,
                                fit: BoxFit.cover,
                              ),
                      )
                    : CircleAvatar(
                        radius: 100,
                        backgroundColor: KLColors.primary,
                        child: Text(
                          getInitials(userData?['name'] ?? ''),
                          style: const TextStyle(
                            fontSize: 48,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                const SizedBox(height: 24),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ElevatedButton(
                      onPressed: onChangeImage,
                      child: Text(profileImagePath == null ? "Add" : "Change"),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton(
                      onPressed: profileImagePath == null ? null : onRemoveImage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            profileImagePath == null ? Colors.grey : Colors.red,
                      ),
                      child: const Text("Remove"),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

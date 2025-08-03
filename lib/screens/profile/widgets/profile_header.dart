import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import '../../../components/kl_colors.dart';
import '../../../components/kl_button.dart';

class ProfileHeader extends StatelessWidget {
  final Map<String, dynamic>? userData;
  final String? profileImagePath;
  final VoidCallback onAvatarTap;
  final VoidCallback onEditPressed;

  const ProfileHeader({
    super.key,
    required this.userData,
    required this.profileImagePath,
    required this.onAvatarTap,
    required this.onEditPressed,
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
    final name = userData?['name'] ?? '';
    final username = userData?['username'] ?? '';
    final email = userData?['email'] ?? '';
    final phone = userData?['phone'] ?? '';

    return Center(
      child: Column(
        children: [
          GestureDetector(
            onTap: onAvatarTap,
            child: CircleAvatar(
              radius: 40,
              backgroundColor: KLColors.primary,
              backgroundImage: profileImagePath != null
                  ? (kIsWeb
                      ? NetworkImage(profileImagePath!)
                      : FileImage(File(profileImagePath!)) as ImageProvider)
                  : null,
              child: profileImagePath == null
                  ? Text(
                      getInitials(name),
                      style: const TextStyle(
                        fontSize: 24,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            name,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          Text(
            username,
            style: const TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 4),
          Text(email, style: const TextStyle(color: Colors.grey)),
          Text(phone, style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 16),
          KLButton(
            label: "Edit Profile",
            onPressed: onEditPressed,
          ),
        ],
      ),
    );
  }
}

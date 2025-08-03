import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../../components/kl_colors.dart';
import '../../widgets/kl_app_bar.dart';
import '../../widgets/app_drawer.dart';
import '../../services/profile_service.dart';
import '../../services/image_picker_service.dart';
import 'edit_profile_screen.dart';
import 'widgets/profile_header.dart';
import 'widgets/profile_details_card.dart';
import 'widgets/avatar_expanded_overlay.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? userData;
  String? profileImagePath;
  bool isAvatarExpanded = false;
  bool isLoading = true;

  final ImagePickerService _imagePickerService = ImagePickerService();

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    final data = await ProfileService().fetchProfile();
    setState(() {
      userData = data;
      isLoading = false;
    });
  }

  void toggleAvatar() {
    setState(() {
      isAvatarExpanded = !isAvatarExpanded;
    });
  }

  void removeImage() {
    setState(() {
      profileImagePath = null;
      isAvatarExpanded = false;
    });
    // TODO: Remove image from backend
  }

  Future<void> changeImage() async {
    final imagePath = await _imagePickerService.pickAndCropImage(context);
    if (imagePath == null) return;

    setState(() {
      profileImagePath = imagePath;
      isAvatarExpanded = false;
    });

    // TODO: Upload cropped image to backend
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          backgroundColor: KLColors.background,
          appBar: const KLAppBar(title: 'My Profile'),
          drawer: const AppDrawer(),
          body: isLoading
              ? const Center(child: CircularProgressIndicator())
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: ListView(
                    children: [
                      const Text(
                        "Profile",
                        style:
                            TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 24),
                      ProfileHeader(
                        userData: userData,
                        profileImagePath: profileImagePath,
                        onAvatarTap: toggleAvatar,
                        onEditPressed: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const EditProfileScreen(),
                            ),
                          );
                          loadProfile(); // Reload after editing
                        },
                      ),
                      const SizedBox(height: 24),
                      ProfileDetailsCard(userData: userData),
                    ],
                  ),
                ),
        ),
        if (isAvatarExpanded)
          AvatarExpandedOverlay(
            userData: userData,
            profileImagePath: profileImagePath,
            onClose: toggleAvatar,
            onChangeImage: changeImage,
            onRemoveImage: removeImage,
          ),
      ],
    );
  }
}

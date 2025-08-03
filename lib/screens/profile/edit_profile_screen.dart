import 'package:flutter/material.dart';
import '../../components/kl_colors.dart';
import '../../widgets/kl_app_bar.dart';
import '../../widgets/app_drawer.dart';
import '../../components/kl_text_field.dart';
import '../../services/profile_service.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _institutionController = TextEditingController();

  bool isLoading = true;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    final profile = await ProfileService().fetchProfile();
    if (profile != null) {
      _nameController.text = profile['name'] ?? '';
      _usernameController.text = profile['username'] ?? '';
      _emailController.text = profile['email'] ?? '';
      _phoneController.text = profile['phone'] ?? '';
      _institutionController.text = profile['institution'] ?? '';
    }
    setState(() {
      isLoading = false;
    });
  }

  Future<void> saveChanges() async {
    setState(() {
      isSaving = true;
    });

    final updatedData = {
      'name': _nameController.text.trim(),
      'username': _usernameController.text.trim(),
      'email': _emailController.text.trim(),
      'phone': _phoneController.text.trim(),
      'institution': _institutionController.text.trim(),
    };

    final success = await ProfileService().updateProfile(updatedData);

    setState(() {
      isSaving = false;
    });

    if (success && mounted) {
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to update profile")),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _institutionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KLColors.background,
      appBar: const KLAppBar(title: 'Edit Profile'),
      drawer: const AppDrawer(),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: ListView(
                children: [
                  const Text(
                    "Update Your Information",
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),
                  KLTextField(
                    controller: _nameController,
                    hintText: "Name",
                  ),
                  const SizedBox(height: 16),
                  KLTextField(
                    controller: _usernameController,
                    hintText: "Username",
                  ),
                  const SizedBox(height: 16),
                  KLTextField(
                    controller: _emailController,
                    hintText: "Email",
                  ),
                  const SizedBox(height: 16),
                  KLTextField(
                    controller: _phoneController,
                    hintText: "Phone Number",
                  ),
                  const SizedBox(height: 16),
                  KLTextField(
                    controller: _institutionController,
                    hintText: "Institution",
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: isSaving ? null : saveChanges,
                      icon: const Icon(Icons.save),
                      label: isSaving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text("Save Changes"),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

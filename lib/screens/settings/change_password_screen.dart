import 'package:flutter/material.dart';
import '../../components/kl_colors.dart';
import '../../components/kl_card.dart';
import '../../widgets/kl_app_bar.dart';
import '../../widgets/app_drawer.dart';
import '../../components/kl_text_field.dart';
import '../../services/account_service.dart'; // Import the service

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentPassword = TextEditingController();
  final _newPassword = TextEditingController();

  final AccountService _accountService = AccountService(); // create service instance

  @override
  void dispose() {
    _currentPassword.dispose();
    _newPassword.dispose();
    super.dispose();
  }

  void _submitChange() async {
    if (_formKey.currentState!.validate()) {
      try {
        final success = await _accountService.changePassword(
          currentPassword: _currentPassword.text,
          newPassword: _newPassword.text,
        );

        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Password changed successfully')),
          );
          _formKey.currentState!.reset();
          _currentPassword.clear();
          _newPassword.clear();
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KLColors.background,
      appBar: const KLAppBar(title: 'Change Password'),
      drawer: const AppDrawer(),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: KLCard(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                KLTextField(
                  controller: _currentPassword,
                  hintText: 'Current Password',
                  isPassword: true,
                  validator: (value) =>
                      value == null || value.isEmpty ? 'Enter current password' : null,
                ),
                const SizedBox(height: 16),
                KLTextField(
                  controller: _newPassword,
                  hintText: 'New Password',
                  isPassword: true,
                  validator: (value) =>
                      value == null || value.length < 6 ? 'Min 6 characters' : null,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _submitChange,
                    child: const Text('Update Password'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

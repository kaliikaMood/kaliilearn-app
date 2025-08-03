import 'package:flutter/material.dart';
import '../components/kl_button.dart'; 

class LogoutConfirmationCard extends StatelessWidget {
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  const LogoutConfirmationCard({
    Key? key,
    required this.onConfirm,
    required this.onCancel,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Confirm Logout'),
      content: const Text('Are you sure you want to logout?'),
      actions: [
        KLButton(
          label: 'Cancel',
          isSecondary: true,
          onPressed: onCancel,
        ),
        KLButton(
          label: 'Logout',
          onPressed: onConfirm,
        ),
      ],
    );
  }
}

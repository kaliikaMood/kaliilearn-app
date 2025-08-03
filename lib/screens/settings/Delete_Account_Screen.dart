import 'package:flutter/material.dart';
import '../../services/account_service.dart';

class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  bool _acknowledged = false;

  Future<void> _handleDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Confirm Account Deletion"),
        content: const Text(
          "Deleting your account is a serious and irreversible action.\n\n"
          "Your account will enter a 30-day deletion process during which you can cancel the request.\n"
          "You will receive weekly email notifications with a link to cancel the deletion.\n\n"
          "After 30 days, your account and all associated data will be permanently deleted and cannot be restored.\n"
          "Additionally, your email address will no longer be allowed to create a new account on this platform.\n\n"
          "Please confirm if you wish to proceed."
        ),
        actions: [
          TextButton(
            child: const Text("Cancel"),
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          TextButton(
            child: const Text("Delete Account"),
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await AccountService().deleteAccount();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Account deletion initiated. Check your email for cancellation options.")),
      );
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${e.toString()}")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Delete Account")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Are you absolutely sure you want to delete your account?",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text(
              "Please read the following important information before proceeding:",
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            const Text("• Your account will be scheduled for permanent deletion 30 days from now."),
            const Text("• You will receive weekly emails during this period with a link to cancel the deletion."),
            const Text("• After 30 days, your account and all data will be permanently deleted and cannot be restored."),
            const Text("• Your email address will no longer be eligible to create a new account."),
            const Text("• This process is irreversible once completed."),
            const SizedBox(height: 24),
            Row(
              children: [
                Checkbox(
                  value: _acknowledged,
                  onChanged: (val) {
                    setState(() {
                      _acknowledged = val ?? false;
                    });
                  },
                ),
                const Expanded(
                  child: Text("I have read and understand the consequences of deleting my account."),
                ),
              ],
            ),
            const Spacer(),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                disabledBackgroundColor: Colors.red.shade200,
              ),
              onPressed: _acknowledged ? () => _handleDelete(context) : null,
              child: const Text("Delete Account Permanently"),
            ),
          ],
        ),
      ),
    );
  }
}

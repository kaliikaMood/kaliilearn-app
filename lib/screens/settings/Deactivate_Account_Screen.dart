import 'package:flutter/material.dart';
import '../../services/account_service.dart';

class DeactivateAccountScreen extends StatefulWidget {
  const DeactivateAccountScreen({super.key});

  @override
  State<DeactivateAccountScreen> createState() => _DeactivateAccountScreenState();
}

class _DeactivateAccountScreenState extends State<DeactivateAccountScreen> {
  bool _acknowledged = false;

  void _handleDeactivate(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Confirm Deactivation"),
        content: const Text("This action will deactivate your account. Are you sure you want to continue?"),
        actions: [
          TextButton(
            child: const Text("Cancel"),
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          TextButton(
            child: const Text("Yes, Deactivate"),
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await AccountService().disableAccount();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Account deactivated")),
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
      appBar: AppBar(title: const Text("Deactivate Account")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Before you go...",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text("Please read the following carefully:"),
            const SizedBox(height: 10),
            const Text("• You will not receive notifications or emails."),
            const Text("• Other users will no longer see your profile."),
            const Text("• Your data will be retained in case you return."),
            const Text("• You can reactivate anytime by logging back in."),
            const SizedBox(height: 24),
            Row(
              children: [
                Checkbox(
                  value: _acknowledged,
                  onChanged: (val) {
                    setState(() => _acknowledged = val ?? false);
                  },
                ),
                const Expanded(
                  child: Text("I understand the consequences of deactivating my account."),
                ),
              ],
            ),
            const Spacer(),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                disabledBackgroundColor: Colors.red.shade200,
              ),
              onPressed: _acknowledged ? () => _handleDeactivate(context) : null,
              child: const Text("Deactivate Account"),
            ),
          ],
        ),
      ),
    );
  }
}

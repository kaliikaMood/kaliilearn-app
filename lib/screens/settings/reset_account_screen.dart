import 'package:flutter/material.dart';
import '../../services/account_service.dart';

class ResetAccountScreen extends StatefulWidget {
  const ResetAccountScreen({super.key});

  @override
  State<ResetAccountScreen> createState() => _ResetAccountScreenState();
}

class _ResetAccountScreenState extends State<ResetAccountScreen> {
  bool _acknowledged = false;
  bool _isLoading = false;

  void _handleReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Confirm Reset"),
        content: const Text(
            "Resetting your account will erase your personal data and preferences. Do you wish to continue?"),
        actions: [
          TextButton(
            child: const Text("Cancel"),
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          TextButton(
            child: const Text("Yes, Reset"),
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isLoading = true);
    try {
      await AccountService().resetAccount();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Account reset successfully")),
      );
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${e.toString()}")),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Reset Account")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Important Notice",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text("Resetting your account will:"),
            const SizedBox(height: 10),
            const Text("• Erase your preferences and saved settings."),
            const Text("• Clear your personal data."),
            const Text("• Keep your account active."),
            const Text("• Allow you to start fresh."),
            const SizedBox(height: 24),
            CheckboxListTile(
              value: _acknowledged,
              onChanged: (val) => setState(() => _acknowledged = val ?? false),
              title: const Text(
                "I understand that this action will reset my account and remove personal data.",
              ),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            const Spacer(),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                disabledBackgroundColor: Colors.orange.shade200,
              ),
              onPressed: _acknowledged && !_isLoading
                  ? () => _handleReset(context)
                  : null,
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text("Reset Account"),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../services/account_service.dart';
import '../../components/kl_colors.dart';
import '../../widgets/kl_app_bar.dart';
import '../../widgets/app_drawer.dart';

class MFASettingsScreen extends StatefulWidget {
  const MFASettingsScreen({super.key});

  @override
  State<MFASettingsScreen> createState() => _MFASettingsScreenState();
}

class _MFASettingsScreenState extends State<MFASettingsScreen> {
  bool _isEnabled = false;
  String _selectedMethod = 'email';
  bool _isLoading = false;

  final List<String> _methods = ['email', 'sms', 'authenticator_app'];

  Future<void> _loadMFASettings() async {
    final settings = await AccountService().getMFASettings();
    setState(() {
      _isEnabled = settings['enabled'] ?? false;
      _selectedMethod = settings['method'] ?? 'email';
    });
  }

  Future<void> _saveMFASettings() async {
    setState(() => _isLoading = true);
    try {
      await AccountService().updateMFASettings(
        enabled: _isEnabled,
        method: _selectedMethod,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("MFA settings updated.")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${e.toString()}")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _loadMFASettings();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KLColors.background,
      appBar: const KLAppBar(title: 'Multi-Factor Authentication'),
      drawer: const AppDrawer(),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            SwitchListTile(
              value: _isEnabled,
              title: const Text("Enable MFA"),
              onChanged: (val) => setState(() => _isEnabled = val),
            ),
            const SizedBox(height: 16),
            if (_isEnabled)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Choose MFA Method", style: TextStyle(fontWeight: FontWeight.bold)),
                  ..._methods.map((method) => RadioListTile<String>(
                        title: Text(method.replaceAll('_', ' ').toUpperCase()),
                        value: method,
                        groupValue: _selectedMethod,
                        onChanged: (val) => setState(() => _selectedMethod = val!),
                      )),
                ],
              ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isLoading ? null : _saveMFASettings,
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Save Settings"),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../components/kl_colors.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  void _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw 'Could not launch $url';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Help & Support'),
        backgroundColor: KLColors.primary,
      ),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.help_outline),
            title: const Text('Help & Support'),
            onTap: () => _launchURL('https://kaliilearn.kerliix.com/support'),
          ),
          ListTile(
            leading: const Icon(Icons.feedback),
            title: const Text('Feedback'),
            onTap: () => _launchURL('https://kaliilearn.kerliix.com/feedback'),
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip),
            title: const Text('Privacy Policy'),
            onTap: () => _launchURL('https://kaliilearn.kerliix.com/privacy-policy'),
          ),
          ListTile(
            leading: const Icon(Icons.gavel),
            title: const Text('Terms of Service'),
            onTap: () => _launchURL('https://kaliilearn.kerliix.com/terms-of-service'),
          ),
          ListTile(
            leading: const Icon(Icons.contact_mail),
            title: const Text('Contact'),
            onTap: () => _launchURL('https://kaliilearn.kerliix.com/contact'),
          ),
          ListTile(
            leading: const Icon(Icons.rule),
            title: const Text('Guidelines'),
            onTap: () => _launchURL('https://kaliilearn.kerliix.com/guidelines'),
          ),
        ],
      ),
    );
  }
}

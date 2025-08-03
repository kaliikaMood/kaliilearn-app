import 'package:flutter/material.dart';
import '../../components/kl_colors.dart';
import '../../widgets/kl_app_bar.dart';
import '../../widgets/app_drawer.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KLColors.background,
      appBar: const KLAppBar(title: 'Settings'),
      drawer: const AppDrawer(),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            const Text(
              "Settings",
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),

            // General Settings Card
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ListTile(
                      leading: const Icon(Icons.notifications),
                      title: const Text("Notifications"),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () => Navigator.of(context).pushNamed('/notifications'),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.security),
                      title: const Text("Multi-Factor Authentication"),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () => Navigator.of(context).pushNamed('/mfa-settings'),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.lock),
                      title: const Text("Change Password"),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () => Navigator.of(context).pushNamed('/change-password'),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.info),
                      title: const Text("About App"),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () => Navigator.of(context).pushNamed('/about'),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Danger Zone Section
            const Text(
              "Danger Zone",
              style: TextStyle(color: Colors.red, fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            Card(
              color: Colors.red.shade50,
              elevation: 2,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.restart_alt, color: Colors.red),
                    title: const Text("Reset Account", style: TextStyle(color: Colors.red)),
                    trailing: const Icon(Icons.arrow_forward_ios, color: Colors.red),
                    onTap: () => Navigator.of(context).pushNamed('/reset-account'),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.pause_circle_filled, color: Colors.red),
                    title: const Text("Deactivate Account", style: TextStyle(color: Colors.red)),
                    trailing: const Icon(Icons.arrow_forward_ios, color: Colors.red),
                    onTap: () => Navigator.of(context).pushNamed('/deactivate-account'),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.delete_forever, color: Colors.red),
                    title: const Text("Delete Account", style: TextStyle(color: Colors.red)),
                    trailing: const Icon(Icons.arrow_forward_ios, color: Colors.red),
                    onTap: () => Navigator.of(context).pushNamed('/delete-account'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

class ProfileDetailsCard extends StatelessWidget {
  final Map<String, dynamic>? userData;

  const ProfileDetailsCard({super.key, required this.userData});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text("Name"),
              subtitle: Text(userData?['name'] ?? ''),
            ),
            ListTile(
              leading: const Icon(Icons.alternate_email),
              title: const Text("Username"),
              subtitle: Text(userData?['username'] ?? ''),
            ),
            ListTile(
              leading: const Icon(Icons.email),
              title: const Text("Email"),
              subtitle: Text(userData?['email'] ?? ''),
            ),
            ListTile(
              leading: const Icon(Icons.phone),
              title: const Text("Phone Number"),
              subtitle: Text(userData?['phone'] ?? ''),
            ),
            ListTile(
              leading: const Icon(Icons.school),
              title: const Text("Institution"),
              subtitle: Text(userData?['institution'] ?? ''),
            ),
          ],
        ),
      ),
    );
  }
}

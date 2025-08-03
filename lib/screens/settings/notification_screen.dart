import 'package:flutter/material.dart';
import '../../components/kl_colors.dart';
import '../../widgets/kl_app_bar.dart';
import '../../widgets/app_drawer.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KLColors.background,
      appBar: const KLAppBar(title: 'Notifications'),
      drawer: const AppDrawer(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          ListTile(
            leading: Icon(Icons.notifications),
            title: Text("Assignment due: Physics Paper"),
            subtitle: Text("Due by Friday"),
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.notifications),
            title: Text("New Resource Uploaded"),
            subtitle: Text("Business Plan Template PDF"),
          ),
        ],
      ),
    );
  }
}

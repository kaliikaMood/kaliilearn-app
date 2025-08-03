import 'package:flutter/material.dart';
import '../../components/kl_button.dart';
import '../../components/kl_colors.dart';
import '../../widgets/kl_app_bar.dart';
import '../../widgets/app_drawer.dart';
import '../../sections/home/ongoing_meetings_section.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KLColors.background,
      appBar: const KLAppBar(title: 'Dashboard'),
      drawer: const AppDrawer(),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const OngoingMeetingsSection(),
            const SizedBox(height: 24),
            Center(
              child: KLButton(
                label: 'Join Meeting',
                onPressed: () {
                  Navigator.pushNamed(context, '/join-meeting');
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

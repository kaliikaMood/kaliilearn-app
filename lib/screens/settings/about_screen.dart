import 'package:flutter/material.dart';
import '../../components/kl_colors.dart';
import '../../widgets/kl_app_bar.dart';
import '../../widgets/app_drawer.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KLColors.background,
      appBar: const KLAppBar(title: 'About App'),
      drawer: const AppDrawer(),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                "KaliiLearn v1.0.0",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16),

              Text(
                "Empowering Learners Across Uganda",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 12),

              Text(
                "KaliiLearn is a collaborative learning platform designed to support Uganda’s new Competency-Based Curriculum. "
                "It connects students from different schools for academic discussions, collaborative research, virtual events, and shared learning projects. "
                "The platform promotes digital literacy, confidence, critical thinking, and active learner participation.",
              ),
              SizedBox(height: 12),

              Text(
                "With a user-friendly interface and tools that support collaboration and guided learning, KaliiLearn enhances educational outcomes while preparing students for the digital future. "
                "It also allows teachers and moderators to engage with learners in meaningful and measurable ways.",
              ),

              SizedBox(height: 24),

              Text(
                "Key Features:",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text("• Inter-school discussions and debates"),
              Text("• Virtual event attendance & permission requests"),
              Text("• Moderated chatrooms with participation control"),
              Text("• Shared resource uploading and access"),
              Text("• Teacher and moderator dashboards"),
              Text("• Live discussions with reactions and activity tracking"),
              Text("• Analytics on student engagement and feedback"),
              Text("• Mobile-first responsive design for all devices"),
              Text("• Offline support for key reading materials"),

              SizedBox(height: 24),
              Divider(),
              SizedBox(height: 16),

              Text(
                "Developed by:",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text("Kerliix Technologies Limited"),

              SizedBox(height: 8),

              Text(
                "Contact:",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text("Email: support@kerliix.com"),
              Text("Website: https://kaliilearn.kerliix.com"),

              SizedBox(height: 16),

              Text(
                "License:",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text("Licensed proprietary software. Unauthorized copying, distribution, or modification is prohibited."),

              SizedBox(height: 16),

              Center(
                child: Text(
                  "© 2025 KaliiLearn. A service by Kerliix. All rights reserved.",
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../components/kl_card.dart';
import '../components/kl_colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(seconds: 2), () {
      Navigator.pushReplacementNamed(context, "/login");
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KLColors.background,
      body: Center(
        child: KLCard(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.school, size: 64, color: KLColors.primary),
              const SizedBox(height: 16),
              Text(
                "KaliiLearn",
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: KLColors.text,
                    ),
              ),
              const SizedBox(height: 8),
              const Text(
                "Empowering Learning Everywhere",
                style: TextStyle(color: KLColors.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

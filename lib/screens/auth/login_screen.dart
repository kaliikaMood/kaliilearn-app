import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../services/auth_service.dart';
import '../../components/kl_button.dart';
import '../../components/kl_text_field.dart';
import '../../components/kl_card.dart';
import '../../components/kl_colors.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final identifierController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLoading = false;
  bool _obscurePassword = true;

  void loginUser() async {
    setState(() => isLoading = true);

    final errorMessage = await AuthService.login(
      identifierController.text.trim(),
      passwordController.text,
    );

    setState(() => isLoading = false);

    if (errorMessage == null && mounted) {
      Navigator.pushReplacementNamed(context, "/dashboard");
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMessage ?? "Login failed")),
        );
      }
    }
  }

  void togglePasswordVisibility() {
    setState(() {
      _obscurePassword = !_obscurePassword;
    });
  }

  Future<void> launchForgotPasswordUrl() async {
    final url = Uri.parse("https://auth.kerliix.com/forgot-password");
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not open forgot password page")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0f2027), Color(0xFF203a43), Color(0xFF2c5364)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: KLCard(
              margin: EdgeInsets.zero,
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.lock_outline, size: 64, color: KLColors.primary),
                  const SizedBox(height: 16),
                  Text(
                    "Welcome Back",
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: KLColors.text,
                        ),
                  ),
                  const SizedBox(height: 24),
                  KLTextField(
                    controller: identifierController,
                    hintText: "Email or Username",
                    isPassword: false,
                  ),
                  const SizedBox(height: 16),
                  KLTextField(
                    controller: passwordController,
                    hintText: "Password",
                    isPassword: _obscurePassword,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword ? Icons.visibility_off : Icons.visibility,
                        color: KLColors.primary,
                      ),
                      onPressed: togglePasswordVisibility,
                    ),
                  ),
                  const SizedBox(height: 24),
                  KLButton(
                    label: isLoading ? "" : "Login",
                    onPressed: isLoading ? () {} : loginUser,
                    isSecondary: false,
                  ),
                  if (isLoading)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      ),
                    ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: launchForgotPasswordUrl,
                    child: const Text(
                      "Forgot Password?",
                      style: TextStyle(color: KLColors.primary),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () {
                      Navigator.pushReplacementNamed(context, "/register");
                    },
                    child: const Text(
                      "Don't have an account? Register",
                      style: TextStyle(color: KLColors.primary),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

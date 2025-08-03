import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../components/kl_button.dart';
import '../../components/kl_text_field.dart';
import '../../components/kl_card.dart';
import '../../components/kl_colors.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLoading = false;
  bool _obscurePassword = true; // <-- Add this for toggle

  void registerUser() async {
    setState(() => isLoading = true);

    final result = await AuthService.register(
      firstNameController.text.trim(),
      lastNameController.text.trim(),
      usernameController.text.trim(),
      emailController.text.trim(),
      passwordController.text,
    );

    setState(() => isLoading = false);

    if (result != null && mounted) {
      Navigator.pushReplacementNamed(
        context,
        "/verify-email",
        arguments: result,
      );
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Registration failed. Please try again.")),
        );
      }
    }
  }

  void togglePasswordVisibility() {
    setState(() {
      _obscurePassword = !_obscurePassword;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: KLCard(
            margin: EdgeInsets.zero,
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.app_registration, size: 64, color: KLColors.primary),
                const SizedBox(height: 16),
                Text("Create Account", style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: KLTextField(
                        controller: firstNameController,
                        hintText: "First Name",
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: KLTextField(
                        controller: lastNameController,
                        hintText: "Last Name",
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                KLTextField(
                  controller: usernameController,
                  hintText: "Username",
                ),
                const SizedBox(height: 12),
                KLTextField(
                  controller: emailController,
                  hintText: "Email",
                ),
                const SizedBox(height: 12),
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
                  label: isLoading ? "" : "Register",
                  onPressed: isLoading ? () {} : registerUser,
                ),
                if (isLoading)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                TextButton(
                  onPressed: () {
                    Navigator.pushReplacementNamed(context, "/login");
                  },
                  child: const Text("Already have an account? Login"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

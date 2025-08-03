import 'package:flutter/material.dart';
import 'dart:async';
import '../../services/auth_service.dart';
import '../../components/kl_button.dart';
import '../../components/kl_card.dart';
import '../../components/kl_colors.dart';

class VerifyEmailScreen extends StatefulWidget {
  final String userId;

  const VerifyEmailScreen({super.key, required this.userId});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  final List<TextEditingController> codeControllers = List.generate(8, (_) => TextEditingController());
  final List<FocusNode> focusNodes = List.generate(8, (_) => FocusNode());

  bool isLoading = false;
  bool isResending = false;
  int resendCooldown = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < 8; i++) {
      codeControllers[i].addListener(() {
        final text = codeControllers[i].text;
        if (text.length > 1) {
          // If user pasted multiple digits, keep only the first
          codeControllers[i].text = text[0];
          codeControllers[i].selection = TextSelection.collapsed(offset: 1);
        }
        if (text.isNotEmpty && i < 7) {
          focusNodes[i + 1].requestFocus();
        } else if (text.isEmpty && i > 0) {
          focusNodes[i - 1].requestFocus();
        }
      });
    }
  }

  @override
  void dispose() {
    for (final c in codeControllers) {
      c.dispose();
    }
    for (final f in focusNodes) {
      f.dispose();
    }
    _timer?.cancel();
    super.dispose();
  }

  void startResendCooldown() {
    setState(() {
      resendCooldown = 60; // 60 seconds cooldown
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (resendCooldown == 0) {
        timer.cancel();
      } else {
        setState(() {
          resendCooldown--;
        });
      }
    });
  }

  String getCode() {
    return codeControllers.map((c) => c.text).join();
  }

  void verifyCode() async {
    final code = getCode();
    if (code.length < 8) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter the full 8-digit code")),
      );
      return;
    }

    setState(() => isLoading = true);
    final success = await AuthService.verifyEmail(widget.userId, code);
    setState(() => isLoading = false);

    if (success && mounted) {
      Navigator.pushReplacementNamed(context, "/dashboard");
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid verification code")),
      );
    }
  }

  void resendCode() async {
    if (resendCooldown > 0) return;

    setState(() => isResending = true);

    final success = await AuthService.resendVerificationCode(widget.userId);

    setState(() => isResending = false);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Verification code resent")),
      );
      startResendCooldown();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to resend verification code")),
      );
    }
  }

  Widget buildCodeBox(int index) {
    return SizedBox(
      width: 40,
      child: TextField(
        controller: codeControllers[index],
        focusNode: focusNodes[index],
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        maxLength: 1,
        decoration: const InputDecoration(
          counterText: '',
          border: OutlineInputBorder(),
        ),
        onChanged: (value) {
          if (value.isNotEmpty && index < 7) {
            focusNodes[index + 1].requestFocus();
          }
          if (value.isEmpty && index > 0) {
            focusNodes[index - 1].requestFocus();
          }
        },
      ),
    );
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
                const Icon(Icons.verified_user, size: 64, color: KLColors.primary),
                const SizedBox(height: 16),
                Text("Verify Your Email", style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 16),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(8, buildCodeBox),
                ),

                const SizedBox(height: 24),

                KLButton(
                  label: isLoading ? "" : "Verify",
                  onPressed: isLoading ? () {} : verifyCode,
                ),
                if (isLoading)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: CircularProgressIndicator(color: Colors.white),
                  ),

                const SizedBox(height: 24),

                TextButton(
                  onPressed: (isResending || resendCooldown > 0) ? null : resendCode,
                  child: Text(
                    isResending
                        ? "Resending..."
                        : (resendCooldown > 0 ? "Resend code in $resendCooldown s" : "Resend verification code"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/splash_screen.dart';

// Auth Screens
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/auth/verify_email_screen.dart';

// Profile screens
import 'screens/profile/profile_screen.dart';
import 'screens/profile/edit_profile_screen.dart';

// Settings screens
import 'screens/settings/settings_screen.dart';
import 'screens/settings/notification_screen.dart';
import 'screens/settings/change_password_screen.dart';
import 'screens/settings/about_screen.dart';
import 'screens/settings/deactivate_account_screen.dart';
import 'screens/settings/delete_account_screen.dart';
import 'screens/settings/reset_account_screen.dart';
import 'screens/settings/mfa_settings_screen.dart';

// Support screen
import 'screens/support/support_screen.dart';

// Dashboard screens
import 'screens/dashboard/home_screen.dart';

// Meeting screens
import 'screens/meeting/create_meeting_screen.dart';
import 'screens/meeting/join_meeting_screen.dart';
import 'screens/meeting/start_meeting_screen.dart';
import 'screens/meeting/waiting_room_screen.dart';
import 'screens/meeting/meeting_screen.dart';

void main() {
  runApp(const KaliiLearnApp());
}

class KaliiLearnApp extends StatelessWidget {
  const KaliiLearnApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KaliiLearn',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        scaffoldBackgroundColor: const Color(0xFFF8F8FC),
        textTheme: GoogleFonts.notoSansTextTheme(),
      ),
      initialRoute: "/",
      routes: {
        "/": (context) => const SplashScreen(),

        // Auth routes
        "/login": (context) => const LoginScreen(),
        "/register": (context) => const RegisterScreen(),
        "/dashboard": (context) => const HomeScreen(),
        "/verify-email": (context) {
          final userId = ModalRoute.of(context)!.settings.arguments as String;
          return VerifyEmailScreen(userId: userId);
        },

        // Profile routes
        "/profile": (context) => const ProfileScreen(),
        "/edit-profile": (context) => const EditProfileScreen(),

        // Setting routes
        "/settings": (context) => const SettingsScreen(),
        "/notifications": (context) => const NotificationScreen(),
        "/change-password": (context) => const ChangePasswordScreen(),
        "/about": (context) => const AboutScreen(),
        "/mfa-settings": (context) => const MFASettingsScreen(),
        "/deactivate-account": (context) => const DeactivateAccountScreen(),
        "/delete-account": (context) => const DeleteAccountScreen(),
        "/reset-account": (context) => const ResetAccountScreen(),

        // Support routes
        "/support": (context) => const SupportScreen(),

        // Meeting routes
        '/create-meeting': (context) => CreateMeetingScreen(),
        '/join-meeting': (context) => const JoinMeetingScreen(),
        '/start-meeting': (context) => const StartMeetingScreen(),
        '/waiting-room': (context) => const WaitingRoomScreen(),
        '/meeting': (context) => const MeetingScreen(),
      },
    );
  }
}

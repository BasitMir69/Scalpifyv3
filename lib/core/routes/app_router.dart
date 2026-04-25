import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/screens/landing_screen.dart';
import '../../features/onboarding/screens/onboarding_screen.dart';
import '../../features/onboarding/screens/create_account_screen.dart';
import '../../features/onboarding/screens/sign_in_screen.dart';
import '../../features/onboarding/screens/profile_setup_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/home/screens/profile_screen.dart';
import '../../features/home/screens/edit_account_screen.dart';
import '../../features/home/screens/language_settings_screen.dart';
import '../../features/home/screens/change_password_screen.dart';
import '../../features/home/screens/help_support_screen.dart';
import '../../features/home/screens/theme_settings_screen.dart';
import '../../features/scan/screens/scan_screen.dart';
import '../../features/scan/screens/result/hair_journey_result_screen.dart';
import '../../features/treatment/screens/treatment_screen.dart';
import '../../features/ask_ai/screens/ask_ai_screen.dart';
import '../../features/scan/models/hair_journey_result.dart';

class AppRoutes {
  static const String splash = '/';
  static const String landing = '/landing';
  static const String onboarding = '/onboarding';
  static const String createAccount = '/create-account';
  static const String signIn = '/sign-in';
  static const String profileSetup = '/profile-setup';
  static const String home = '/home';
  static const String profile = '/profile';
  static const String editAccount = '/profile/edit-account';
  static const String language = '/profile/language';
  static const String changePassword = '/profile/change-password';
  static const String helpSupport = '/profile/help-support';
  static const String faq = '/profile/faq';
  static const String terms = '/profile/terms';
  static const String privacy = '/profile/privacy';
  static const String appearance = '/profile/appearance';
  static const String scan = '/scan';
  static const String hairJourneyResult = '/scan/result';
  static const String treatment = '/treatment';
  static const String askAi = '/ask-ai';
}

class AppRouter {
  late final GoRouter _router = GoRouter(
    initialLocation: AppRoutes.landing,
    debugLogDiagnostics: true,
    routes: [
      GoRoute(
        path: AppRoutes.landing,
        builder: (context, state) => const LandingScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.createAccount,
        builder: (context, state) => const CreateAccountScreen(),
      ),
      GoRoute(
        path: AppRoutes.signIn,
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: AppRoutes.profileSetup,
        builder: (context, state) => const ProfileSetupScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.editAccount,
        builder: (context, state) => const EditAccountScreen(),
      ),
      GoRoute(
        path: AppRoutes.language,
        builder: (context, state) => const LanguageSettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.changePassword,
        builder: (context, state) => const ChangePasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.helpSupport,
        builder: (context, state) => const HelpSupportScreen(),
      ),
      GoRoute(
        path: AppRoutes.faq,
        builder: (context, state) => const FaqScreen(),
      ),
      GoRoute(
        path: AppRoutes.terms,
        builder: (context, state) => const TermsConditionsScreen(),
      ),
      GoRoute(
        path: AppRoutes.privacy,
        builder: (context, state) => const PrivacyPolicyScreen(),
      ),
      GoRoute(
        path: AppRoutes.appearance,
        builder: (context, state) => const ThemeSettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.scan,
        builder: (context, state) => const ScanScreen(),
      ),
      GoRoute(
        path: AppRoutes.hairJourneyResult,
        builder: (context, state) {
          final extra = state.extra;
          if (extra is HairJourneyResult) {
            return HairJourneyResultScreen(result: extra);
          }

          return Scaffold(
            appBar: AppBar(title: const Text('Your Hair Journey')),
            body: Center(
              child: Text(
                extra == null
                    ? 'No hair journey result was provided.'
                    : 'Unexpected hair journey data was provided.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.treatment,
        builder: (context, state) => const TreatmentScreen(),
      ),
      GoRoute(
        path: AppRoutes.askAi,
        builder: (context, state) => const AskAiScreen(),
      ),
    ],
  );

  GoRouter get router => _router;
}

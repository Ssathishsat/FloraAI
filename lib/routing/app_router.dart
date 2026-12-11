import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/scanner/scanner_screen.dart';
import '../screens/scanner/image_preview_screen.dart';
import '../screens/scanner/identification_loading_screen.dart';
import '../screens/plant_detail/identification_result_screen.dart';
import '../screens/plant_detail/plant_detail_screen.dart';
import '../screens/chatbot/chatbot_screen.dart';
import '../screens/chatbot/chat_history_screen.dart';
import '../screens/history/history_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/settings/settings_screen.dart';

class AppRoutes {
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const home = '/home';
  static const scanner = '/scanner';
  static const imagePreview = '/image-preview';
  static const identificationLoading = '/identifying';
  static const identificationResult = '/result';
  static const plantDetail = '/plant/:plantId';
  static const chatbot = '/chatbot';
  static const chatHistory = '/chat-history';
  static const history = '/history';
  static const profile = '/profile';
  static const settings = '/settings';
}

/// Single router instance. Navigation after auth changes is done
/// explicitly (login/register/logout call context.go) instead of
/// recreating the router, which caused mid-request navigation resets.
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    redirect: (context, state) {
      final auth = ref.read(authProvider);
      final loc = state.matchedLocation;

      const authRoutes = [
        AppRoutes.login,
        AppRoutes.register,
        AppRoutes.forgotPassword,
        AppRoutes.onboarding,
      ];
      final isAuthRoute = authRoutes.contains(loc);

      // Logged-in users are pushed away from auth screens
      if (auth.status == AuthStatus.authenticated && isAuthRoute) {
        return AppRoutes.home;
      }
      return null;
    },
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (_, __) => const SplashScreen()),
      GoRoute(path: AppRoutes.onboarding, builder: (_, __) => const OnboardingScreen()),
      GoRoute(path: AppRoutes.login, builder: (_, __) => const LoginScreen()),
      GoRoute(path: AppRoutes.register, builder: (_, __) => const RegisterScreen()),
      GoRoute(path: AppRoutes.forgotPassword, builder: (_, __) => const ForgotPasswordScreen()),
      GoRoute(path: AppRoutes.home, builder: (_, __) => const HomeScreen()),
      GoRoute(path: AppRoutes.scanner, builder: (_, __) => const ScannerScreen()),
      GoRoute(path: AppRoutes.imagePreview,
          builder: (_, state) => ImagePreviewScreen(imagePath: state.extra as String)),
      GoRoute(path: AppRoutes.identificationLoading, builder: (_, __) => const IdentificationLoadingScreen()),
      GoRoute(path: AppRoutes.identificationResult, builder: (_, __) => const IdentificationResultScreen()),
      GoRoute(path: AppRoutes.plantDetail,
          builder: (_, state) => PlantDetailScreen(plantId: state.pathParameters['plantId']!)),
      GoRoute(path: AppRoutes.chatbot,
          builder: (_, state) => ChatbotScreen(plantId: state.extra as String?)),
      GoRoute(path: AppRoutes.chatHistory, builder: (_, __) => const ChatHistoryScreen()),
      GoRoute(path: AppRoutes.history, builder: (_, __) => const HistoryScreen()),
      GoRoute(path: AppRoutes.profile, builder: (_, __) => const ProfileScreen()),
      GoRoute(path: AppRoutes.settings, builder: (_, __) => const SettingsScreen()),
    ],
    errorBuilder: (context, state) => Scaffold(
        body: Center(child: Text('Page not found: ${state.error}'))));
});

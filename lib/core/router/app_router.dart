import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/splash/presentation/screens/splash_screen.dart';
import '../../features/voice/domain/models/voice_enums.dart';
import '../../features/voice/presentation/screens/voice_conversation_screen.dart';
import '../../features/voice/presentation/screens/voice_history_list_screen.dart';
import '../../features/voice/presentation/screens/voice_safety_escalation_screen.dart';
import '../../features/voice/presentation/screens/voice_session_detail_screen.dart';
import '../../features/voice/presentation/screens/voice_summary_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/voice/:mode',
        builder: (context, state) {
          final modeParam = state.pathParameters['mode'] ?? SessionMode.stressSupport.name;
          final mode = SessionMode.values.firstWhere(
            (item) => item.name == modeParam,
            orElse: () => SessionMode.stressSupport,
          );
          return VoiceConversationScreen(mode: mode);
        },
      ),
      GoRoute(
        path: '/voice/summary/stress/:id',
        builder: (context, state) => StressSupportSummaryScreen(
          sessionId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/voice/summary/food/:id',
        builder: (context, state) => FoodSymptomSummaryScreen(
          sessionId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/voice/safety/:id',
        builder: (context, state) => VoiceSafetyEscalationScreen(
          sessionId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/history',
        builder: (context, state) => const VoiceHistoryListScreen(),
      ),
      GoRoute(
        path: '/voice/sessions/:id',
        builder: (context, state) => VoiceSessionDetailScreen(
          sessionId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
    redirect: (context, state) {
      final location = state.matchedLocation;
      final loggingIn = location == '/login' || location == '/register';
      final isRoot = location == '/';
      final user = authState.valueOrNull;
      final loading = authState.isLoading;

      if (loading) {
        return isRoot ? null : '/';
      }

      if (user == null) {
        return loggingIn ? null : '/login';
      }

      if (isRoot || loggingIn) {
        return '/home';
      }

      return null;
    },
  );
});

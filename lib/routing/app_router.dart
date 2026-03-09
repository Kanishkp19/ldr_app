import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/presentation/screens/splash_screen.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/register_screen.dart';
import '../features/auth/presentation/screens/forgot_password_screen.dart';
import '../features/pairing/presentation/screens/pairing_screen.dart';
import '../features/home/presentation/screens/main_shell.dart';
import '../features/memories/presentation/screens/memory_detail_screen.dart';
import '../features/memories/presentation/screens/add_memory_screen.dart';
import '../features/profile/presentation/screens/edit_profile_screen.dart';
import '../features/profile/presentation/screens/settings_screen.dart';
import '../features/themes/presentation/screens/theme_selection_screen.dart';
import '../features/calls/presentation/screens/call_lobby_screen.dart';
import '../features/calls/presentation/screens/video_call_screen.dart';
import '../features/calls/presentation/screens/voice_call_screen.dart';
import '../features/calls/presentation/screens/incoming_call_screen.dart';
import '../features/calls/domain/models/call_state.dart';
import '../features/watch_together/presentation/screens/watch_together_home_screen.dart';
import '../features/watch_together/presentation/screens/watch_player_screen.dart';
import '../features/games/presentation/screens/games_hub_screen.dart';
import '../features/games/presentation/screens/truth_or_dare_screen.dart';
import '../features/games/presentation/screens/would_you_rather_screen.dart';
import '../features/games/presentation/screens/couple_quiz_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    debugLogDiagnostics: false,
    routes: [
      GoRoute(path: '/', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
      GoRoute(path: '/forgot-password', builder: (_, __) => const ForgotPasswordScreen()),
      GoRoute(path: '/pairing', builder: (_, __) => const PairingScreen()),

      // Main shell tabs
      GoRoute(path: '/home',     builder: (_, __) => const MainShell(currentIndex: 0)),
      GoRoute(path: '/chat',     builder: (_, __) => const MainShell(currentIndex: 1)),
      GoRoute(path: '/memories', builder: (_, __) => const MainShell(currentIndex: 2)),
      GoRoute(path: '/profile',  builder: (_, __) => const MainShell(currentIndex: 3)),

      // Memories
      GoRoute(path: '/memories/add', builder: (_, __) => const AddMemoryScreen()),
      GoRoute(
        path: '/memories/:id',
        builder: (_, state) => MemoryDetailScreen(memoryId: state.pathParameters['id']!),
      ),

      // Profile
      GoRoute(path: '/profile/edit',     builder: (_, __) => const EditProfileScreen()),
      GoRoute(path: '/profile/settings', builder: (_, __) => const SettingsScreen()),
      GoRoute(path: '/profile/theme',    builder: (_, __) => const ThemeSelectionScreen()),

      // Calls
      GoRoute(
        path: '/call/lobby',
        builder: (_, state) {
          final type = state.uri.queryParameters['type'] == 'video'
              ? CallType.video : CallType.voice;
          return CallLobbyScreen(callType: type);
        },
      ),
      GoRoute(path: '/call/video',    builder: (_, __) => const VideoCallScreen()),
      GoRoute(path: '/call/voice',    builder: (_, __) => const VoiceCallScreen()),
      GoRoute(
        path: '/call/incoming',
        builder: (_, state) => IncomingCallScreen(invite: state.extra as CallInvite),
      ),

      // Watch Together
      GoRoute(path: '/watch',        builder: (_, __) => const WatchTogetherHomeScreen()),
      GoRoute(path: '/watch/player', builder: (_, __) => const WatchPlayerScreen()),

      // Games
      GoRoute(path: '/games',               builder: (_, __) => const GamesHubScreen()),
      GoRoute(path: '/games/truth-or-dare', builder: (_, __) => const TruthOrDareScreen()),
      GoRoute(path: '/games/would-you-rather', builder: (_, __) => const WouldYouRatherScreen()),
      GoRoute(path: '/games/quiz',          builder: (_, __) => const CoupleQuizScreen()),
    ],
  );
});

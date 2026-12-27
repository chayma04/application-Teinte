import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:teinte/blocs/auth/auth_bloc.dart';
import 'package:teinte/blocs/analysis/analysis_bloc.dart';
import 'package:teinte/presentation/screens/analysis/analysis_screen.dart';
import 'package:teinte/presentation/screens/auth/login_screen.dart';
import 'package:teinte/presentation/screens/auth/signup_screen.dart';
import 'package:teinte/presentation/screens/capture/capture_screen.dart';
import 'package:teinte/presentation/screens/history/history_screen.dart';
import 'package:teinte/presentation/screens/chat/chat_screen.dart';
import 'package:teinte/presentation/screens/profile/profile_screen.dart';
import 'package:teinte/presentation/screens/wardrobe/wardrobe_match_screen.dart';

class AppRouter {
  final AuthBloc authBloc;
  final AnalysisBloc analysisBloc;

  AppRouter({
    required this.authBloc,
    required this.analysisBloc,
  });

  late final GoRouter router = GoRouter(
    initialLocation: '/login',
    refreshListenable: _StreamListenable(authBloc.stream),
    debugLogDiagnostics: kDebugMode,
    redirect: (context, state) {
      final authState = context.read<AuthBloc>().state;
      if (authState is AuthLoading || authState is AuthError) return null;
      final isAuthenticated = authState is Authenticated;
      final isAuthRoute = state.matchedLocation == '/login' ||
          state.matchedLocation == '/signup';

      // If not authenticated and trying to access protected route
      if (!isAuthenticated && !isAuthRoute) {
        return '/login';
      }

      // If authenticated and on auth route, go to capture
      if (isAuthenticated && isAuthRoute) {
        return '/capture';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: '/capture',
        builder: (context, state) => const CaptureScreen(),
      ),
      GoRoute(
        path: '/analysis',
        builder: (context, state) => const AnalysisScreen(),
      ),
      GoRoute(
        path: '/history',
        builder: (context, state) => const HistoryScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/chat',
        builder: (context, state) => const ChatScreen(),
      ),
      GoRoute(
        path: '/wardrobe',
        builder: (context, state) => const WardrobeMatchScreen(),
      ),
    ],
  );
}

class _StreamListenable extends ChangeNotifier {
  _StreamListenable(Stream<dynamic> stream) {
    _sub = stream.listen((_) => notifyListeners());
  }
  late final StreamSubscription<dynamic> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
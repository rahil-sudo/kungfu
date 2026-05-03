// lib/core/router/app_router.dart
// DragonFist — GoRouter configuration with named routes and auth guards.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'route_names.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/student/presentation/student_shell.dart';
import '../../features/teacher/presentation/teacher_shell.dart';
import '../../features/auth/presentation/register_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    debugLogDiagnostics: false,
    routes: [
      // ── Splash ──────────────────────────────────────────────────────────
      GoRoute(
        path: '/',
        name: RouteNames.splash,
        builder: (ctx, state) => const SplashScreen(),
      ),

      // ── Login ────────────────────────────────────────────────────────────
      GoRoute(
        path: '/login',
        name: RouteNames.login,
        builder: (ctx, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        name: RouteNames.teacherRegister,
        builder: (ctx, state) => const RegisterScreen(),
      ),

      // ── Student shell ────────────────────────────────────────────────────
      GoRoute(
        path: '/student',
        name: RouteNames.studentShell,
        builder: (ctx, state) => const StudentShell(),
      ),

      // ── Teacher shell ────────────────────────────────────────────────────
      GoRoute(
        path: '/teacher',
        name: RouteNames.teacherShell,
        builder: (ctx, state) => const TeacherShell(),
      ),
    ],

    // ── Global auth redirect guard ─────────────────────────────────────────
    redirect: (context, state) {
      final isLoggedIn =
          Supabase.instance.client.auth.currentUser != null;
      final isSplash = state.matchedLocation == '/';
      final isLogin = state.matchedLocation == '/login';
      final isRegister = state.matchedLocation == '/register';

      // Allow splash, login and register to always show
      if (isSplash || isLogin || isRegister) return null;

      // Require auth for all other routes
      if (!isLoggedIn) return '/login';

      return null;
    },
  );
});
